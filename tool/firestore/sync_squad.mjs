#!/usr/bin/env node
// Kadro / teknik ekip / destek ekibi verisini (squad.json) Firestore ile eşitler.
//
// Firestore'daki `teams/erzurumspor/players` ve `teams/erzurumspor/staffs` koleksiyonlarını
// squad.json ile birebir aynı hale getirir: listede olanlar sabit kimlikle (ör. `erkan-anapa`)
// yazılır, listede olmayan eski kayıtlar silinir. Tekrar çalıştırmak güvenlidir.
//
// Kullanım:
//   node tool/firestore/sync_squad.mjs            → yalnızca ne değişeceğini gösterir (yazmaz)
//   GOOGLE_APPLICATION_CREDENTIALS=/yol/servis-hesabi.json \
//     node tool/firestore/sync_squad.mjs --apply  → Firestore'a yazar
//
// Servis hesabı anahtarı: Firebase Console → Proje ayarları → Hizmet hesapları →
// "Yeni özel anahtar oluştur". Dosyayı repo DIŞINDA tut; asla commit'leme.
// Admin yetkisiyle yazıldığı için Firestore kuralları (yalnızca admin yazar) engel olmaz.
//
// Harici paket kullanmaz (Node 18+: fetch ve crypto yerleşik).

import { createSign } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const PROJECT_ID = 'erzurumspor-app';
const TEAM_PATH = 'teams/erzurumspor';
const COLLECTIONS = { players: `${TEAM_PATH}/players`, staffs: `${TEAM_PATH}/staffs` };
const DOCS_ROOT = `projects/${PROJECT_ID}/databases/(default)/documents`;
const API = `https://firestore.googleapis.com/v1/${DOCS_ROOT}`;

const apply = process.argv.includes('--apply');
const here = dirname(fileURLToPath(import.meta.url));
const squad = JSON.parse(readFileSync(join(here, 'squad.json'), 'utf8'));

// --- Firestore REST yardımcıları -------------------------------------------------------

/** JS değerini Firestore REST "Value" biçimine çevirir. */
function toValue(value) {
  if (typeof value === 'boolean') return { booleanValue: value };
  if (Number.isInteger(value)) return { integerValue: String(value) };
  if (typeof value === 'number') return { doubleValue: value };
  return { stringValue: String(value) };
}

function toFields(item) {
  const fields = {};
  for (const [key, value] of Object.entries(item)) {
    if (key !== 'id') fields[key] = toValue(value);
  }
  return fields;
}

/** Koleksiyondaki mevcut belgeleri {id, name} olarak okur (okuma herkese açık, yetki gerekmez). */
async function listDocs(collectionPath) {
  const docs = [];
  let pageToken = '';
  do {
    const url = `${API}/${collectionPath}?pageSize=300&mask.fieldPaths=name&mask.fieldPaths=jerseyNumber${pageToken ? `&pageToken=${pageToken}` : ''}`;
    const res = await fetch(url);
    if (!res.ok) throw new Error(`Okuma hatası (${collectionPath}): HTTP ${res.status} ${await res.text()}`);
    const body = await res.json();
    for (const doc of body.documents ?? []) {
      docs.push({ id: doc.name.split('/').pop(), name: doc.fields?.name?.stringValue ?? '?' });
    }
    pageToken = body.nextPageToken ?? '';
  } while (pageToken);
  return docs;
}

/** Servis hesabı anahtarıyla imzalı JWT üretip Google'dan erişim anahtarı alır. */
async function accessToken() {
  const keyPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
  if (!keyPath) throw new Error('GOOGLE_APPLICATION_CREDENTIALS tanımlı değil (servis hesabı JSON yolu).');
  const key = JSON.parse(readFileSync(keyPath, 'utf8'));
  if (key.project_id !== PROJECT_ID) {
    throw new Error(`Servis hesabı başka bir projeye ait: ${key.project_id} (beklenen ${PROJECT_ID}).`);
  }

  const now = Math.floor(Date.now() / 1000);
  const encode = (obj) => Buffer.from(JSON.stringify(obj)).toString('base64url');
  const unsigned = `${encode({ alg: 'RS256', typ: 'JWT' })}.${encode({
    iss: key.client_email,
    scope: 'https://www.googleapis.com/auth/datastore',
    aud: key.token_uri,
    iat: now,
    exp: now + 3600,
  })}`;
  const signature = createSign('RSA-SHA256').update(unsigned).sign(key.private_key, 'base64url');

  const res = await fetch(key.token_uri, {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: `${unsigned}.${signature}`,
    }),
  });
  if (!res.ok) throw new Error(`Erişim anahtarı alınamadı: HTTP ${res.status} ${await res.text()}`);
  return (await res.json()).access_token;
}

/** Tüm yazma/silme işlemlerini tek atomik `commit` ile uygular (ya hepsi ya hiçbiri). */
async function commit(writes, token) {
  const res = await fetch(`${API}:commit`, {
    method: 'POST',
    headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json' },
    body: JSON.stringify({ writes }),
  });
  if (!res.ok) throw new Error(`Yazma hatası: HTTP ${res.status} ${await res.text()}`);
  return (await res.json()).writeResults?.length ?? 0;
}

// --- Plan ve uygulama ------------------------------------------------------------------

async function main() {
  const writes = [];
  for (const [key, collectionPath] of Object.entries(COLLECTIONS)) {
    const items = squad[key];
    const wanted = new Set(items.map((item) => item.id));
    const existing = await listDocs(collectionPath);
    const existingIds = new Set(existing.map((doc) => doc.id));
    const stale = existing.filter((doc) => !wanted.has(doc.id));
    const added = items.filter((item) => !existingIds.has(item.id));

    console.log(`\n${collectionPath}`);
    console.log(`  Firestore'da şu an: ${existing.length}, squad.json: ${items.length}`);
    console.log(`  Yeni eklenecek (${added.length}): ${added.map((i) => i.name).join(', ') || '-'}`);
    console.log(`  Güncellenecek (${items.length - added.length})`);
    console.log(`  Silinecek (${stale.length}): ${stale.map((doc) => doc.name).join(', ') || '-'}`);

    for (const item of items) {
      writes.push({ update: { name: `${DOCS_ROOT}/${collectionPath}/${item.id}`, fields: toFields(item) } });
    }
    for (const doc of stale) writes.push({ delete: `${DOCS_ROOT}/${collectionPath}/${doc.id}` });
  }

  if (!apply) {
    console.log(`\nDeneme modu: hiçbir şey yazılmadı. Uygulamak için --apply ile çalıştır (${writes.length} işlem).`);
  } else {
    const count = await commit(writes, await accessToken());
    console.log(`\n✅ ${count} işlem Firestore'a uygulandı.`);
  }
}

main().catch((error) => {
  console.error(`\n❌ ${error.message}`);
  process.exit(1);
});
