#!/bin/bash
# Publica en Instagram por Make, sin pasar por Claude.
# Uso:
#   ./publicar.sh feed     textos/7-play-testers.txt posts/7-play-testers.png
#   ./publicar.sh carrusel textos/x.txt posts/a.png posts/b.png ...
#   ./publicar.sh historia - posts/7-historia-play.png
#   ./publicar.sh reel     textos/x.txt https://.../video.mp4
# Las imágenes PNG se pasan a JPG, se suben al repo y se usa su link público.
# Resultado: "ok ..." = publicado. "Accepted" = falló (mirá History en Make).
set -euo pipefail
cd "$(dirname "$0")"

tipo="$1"; texto="$2"; shift 2 || { sed -n 2,9p "$0"; exit 1; }
[ $# -gt 0 ] || { sed -n 2,9p "$0"; exit 1; }

urls=()
subir=()
for f in "$@"; do
  if [[ "$f" == http* ]]; then urls+=("$f"); continue; fi
  jpg="${f%.*}.jpg"
  [ "$f" = "$jpg" ] || sips -s format jpeg -s formatOptions 92 "$f" --out "$jpg" >/dev/null
  subir+=("$jpg")
  urls+=("https://raw.githubusercontent.com/UCH4/One-/main/marketing/$jpg")
done

if [ ${#subir[@]} -gt 0 ]; then
  # Solo desde la rama de trabajo: así no se suben a main cosas de otra rama.
  rama=$(git rev-parse --abbrev-ref HEAD)
  if [ "$rama" != "portada" ]; then echo "Estás en la rama $rama: pasate a portada para publicar." >&2; exit 1; fi
  git add "${subir[@]}"
  git diff --cached --quiet || git -c commit.gpgsign=false commit -qm "Imágenes para publicar"
  git push -q origin portada portada:main
  echo "Esperando que GitHub sirva las imágenes..."
  sleep 8
fi

node publicar-make.mjs "$tipo" "$texto" "${urls[@]}"
