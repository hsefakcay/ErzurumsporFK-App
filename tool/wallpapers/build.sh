#!/bin/bash
# design/wallpapers içindeki logosuz görsellerden uygulamadaki duvar kağıtlarını üretir.
#
#   tool/wallpapers/build.sh        (ffmpeg ve cwebp gerekir: brew install ffmpeg webp)
#
# Çıktı 1440x3120 (9:19,5) WebP. Kaynaklar 9:16 olduğundan yanlardan kırpmak yerine
# koyu zemin yukarı ve aşağı uzatılır. Logo yapay zekâya çizdirilmez, gerçek logo eklenir.
set -euo pipefail
cd "$(dirname "$0")/../.."

LOGO=assets/images/erzurumspor_logo.png
OUT=assets/images/wallpapers
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# build <ad> <extend|crop> <üst boşluk> <logo genişliği> <logo merkezi y>
build() {
  local name=$1 mode=$2 top=$3 logo_w=$4 logo_y=$5 src fit
  src=$(ls design/wallpapers/"$name".* | head -1)

  if [ "$mode" = extend ]; then
    # Uzayan kısım: kenarın bulanık yansıması; asıl görsel 160 piksellik yumuşak geçişle üstüne gelir.
    local bottom=$((3120 - 2560 - top))
    fit="scale=1440:2560:flags=lanczos,format=gbrp,split[a][b];
      [a]pad=1440:3120:0:${top},fillborders=top=${top}:bottom=${bottom}:mode=mirror,gblur=sigma=70[back];
      [b]format=gbrap,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='255*min(1,min(Y,H-1-Y)/160)'[front];
      [back][front]overlay=0:${top}:format=gbrp"
  else
    fit="scale=-2:3120:flags=lanczos,crop=1440:3120"
  fi

  # Logonun altına yumuşak gölge; hafif gren koyu geçişlerdeki bantlaşmayı gizler.
  ffmpeg -v error -y -i "$src" -i "$LOGO" -filter_complex "
    [0]${fit},unsharp=5:5:0.4,noise=alls=3:allf=u[bg];
    [1]scale=${logo_w}:-2:flags=lanczos,format=rgba,pad=iw+160:ih+160:80:80:color=black@0,split[l][s];
    [s]colorchannelmixer=rr=0:gg=0:bb=0:aa=0.65,gblur=sigma=22:planes=15[shadow];
    [bg][shadow]overlay=(W-w)/2:${logo_y}-h/2+10[x];
    [x][l]overlay=(W-w)/2:${logo_y}-h/2" -frames:v 1 "$TMP/$name.png"
  cwebp -quiet -q 88 -m 6 "$TMP/$name.png" -o "$OUT/$name.webp"
  echo "$name: $(($(stat -f%z "$OUT/$name.webp") / 1024)) KB"
}

build kartal       extend 300 230 2560 &
build cifte_minare extend 330 230 2700 &
build palandoken   extend 200 230 2560 &
build forma        crop   0   560 1640 &
wait
