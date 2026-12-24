// Oynanmış maçları TheSportsDB'den assets/data/results.json dosyasına yazar.
//
//   node tool/sportsdb/update_results.mjs
//
// Dosya uygulamayla birlikte gelir; Sonuçlar sekmesi ilk açılışta istek harcamadan
// dolar. Dosyada olan haftalar tekrar istenmez. Ücretsiz anahtar kısa sürede ~10
// istekten sonra birkaç dakika engellediği için istekler arasında beklenir.
import { readFile, writeFile } from 'node:fs/promises';

const API = 'https://www.thesportsdb.com/api/v1/json/123';
const TEAM = '134272';
const LEAGUE = '4339';
const CUP = '4960';
const PAUSE_MS = 8000;
const FILE = new URL('../../assets/data/results.json', import.meta.url);

// Match.fromSportsDbJson ve arşivin kullandığı alanlar.
const FIELDS = [
  'idEvent', 'idLeague', 'strLeague', 'strSeason', 'intRound', 'idHomeTeam', 'idAwayTeam',
  'strHomeTeam', 'strAwayTeam', 'strHomeTeamBadge', 'strAwayTeamBadge', 'intHomeScore',
  'intAwayScore', 'strStatus', 'strTimestamp', 'dateEvent', 'strTime', 'strTimeLocal', 'strVenue',
];
const FINISHED = ['FT', 'AET', 'PEN', 'AP', 'AWD', 'WO'];

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function get(path) {
  for (let attempt = 0; attempt < 4; attempt++) {
    const response = await fetch(`${API}/${path}`);
    if (response.ok) {
      const body = await response.json();
      await sleep(PAUSE_MS);
      return Object.values(body)[0] ?? [];
    }
    const wait = Number(response.headers.get('retry-after') ?? 60) + 2;
    console.log(`${path}: HTTP ${response.status}, ${wait} sn bekleniyor`);
    await sleep(wait * 1000);
  }
  throw new Error(`${path} alınamadı`);
}

const archive = JSON.parse(await readFile(FILE, 'utf8').catch(() => '{}'));
const add = (events) => {
  for (const event of events) {
    const ours = event.idHomeTeam === TEAM || event.idAwayTeam === TEAM;
    if (!ours || !FINISHED.includes(event.strStatus)) continue;
    archive[event.idEvent] = Object.fromEntries(FIELDS.map((name) => [name, event[name] ?? null]));
  }
};

const near = [
  ...(await get(`eventsnext.php?id=${TEAM}`)),
  ...(await get(`eventslast.php?id=${TEAM}`)),
];
add(near);

const { strSeason: season } = near[0];
const current = Math.max(...near.filter((e) => e.idLeague === LEAGUE).map((e) => Number(e.intRound)), 0);
const known = new Set(
  Object.values(archive)
    .filter((e) => e.idLeague === LEAGUE && e.strSeason === season)
    .map((e) => Number(e.intRound)),
);
for (let round = 1; round <= current; round++) {
  if (!known.has(round)) add(await get(`eventsround.php?id=${LEAGUE}&r=${round}&s=${season}`));
}
add(await get(`eventsround.php?id=${CUP}&r=0&s=${season}`));

const sorted = Object.fromEntries(
  Object.entries(archive)
    .filter(([, event]) => event.strSeason === season)
    .sort(([, a], [, b]) => a.dateEvent.localeCompare(b.dateEvent)),
);
await writeFile(FILE, `${JSON.stringify(sorted, null, 1)}\n`);
console.log(`${Object.keys(sorted).length} maç yazıldı (${season}, ${current}. haftaya kadar)`);
