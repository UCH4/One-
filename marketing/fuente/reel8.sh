#!/bin/bash
# Arma el reel 8 (1080x1920, ~18,5 s) con las láminas 8-reel-*.png, voz de `say` y una base sintetizada.
# Uso: python3 marketing/fuente/armar.py 8-reel && bash marketing/fuente/reel8.sh
set -e
cd "$(dirname "$0")/../posts"
TMP=$(mktemp -d)
VOZ=Paulina
FRASES=("¿Te falta uno para el cinco?" "Con One armás el partido en segundos." "O te sumás a uno cerca tuyo."
        "¿Último momento? Pagá un reemplazo." "Y después, calificá a tus compañeros." "Bajala en Google Play. Link en la bio.")
DUR=3.5; FUNDIDO=0.5; PASO=3.0; N=6; TOTAL=18.5
# 1. Cada lámina con un zoom suave.
for i in $(seq 1 $N); do
  ffmpeg -y -loglevel error -loop 1 -framerate 30 -t $DUR -i 8-reel-$i.png \
    -vf "scale=2160:3840,zoompan=z='1+0.0007*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=1080x1920:fps=30,format=yuv420p" \
    -t $DUR "$TMP/v$i.mp4"
  say -v $VOZ -r 195 -o "$TMP/a$i.aiff" "${FRASES[$((i-1))]}"
done
# 2. Transiciones entre láminas.
ENT=""; FIL=""; ant="0:v"
for i in $(seq 1 $N); do ENT="$ENT -i $TMP/v$i.mp4"; done
for i in $(seq 2 $N); do
  off=$(echo "($i-1)*$PASO" | bc); sal="x$i"; [ $i -eq $N ] && sal="vout"
  tipo=slideleft; [ $i -eq $N ] && tipo=fade
  FIL="$FIL[$ant][$((i-1)):v]xfade=transition=$tipo:duration=$FUNDIDO:offset=$off[$sal];"; ant="$sal"
done
ffmpeg -y -loglevel error $ENT -filter_complex "${FIL%;}" -map "[vout]" -c:v libx264 -crf 20 -pix_fmt yuv420p "$TMP/video.mp4"
# 3. Voz (cada frase arranca con su lámina) + base: bombo a 120 bpm, bajo y un acorde suave.
AIN=""; AF=""; MIX=""
for i in $(seq 1 $N); do
  AIN="$AIN -i $TMP/a$i.aiff"; ms=$(echo "(($i-1)*$PASO+0.25)*1000/1" | bc)
  AF="$AF[$((i-1)):a]aresample=44100,aformat=channel_layouts=stereo,adelay=$ms|$ms[f$i];"; MIX="$MIX[f$i]"
done
BASE="aevalsrc='0.9*sin(2*PI*(50+90*exp(-30*mod(t,0.5)))*mod(t,0.5))*exp(-9*mod(t,0.5))+0.25*sin(2*PI*(55*(1+0.5*gte(mod(t,4),2)))*t)*(1-mod(t,0.5))+0.06*(sin(2*PI*220*t)+sin(2*PI*277.2*t)+sin(2*PI*329.6*t))+0.05*(random(0)-0.5)*exp(-40*mod(t+0.25,0.5))':s=44100:d=$TOTAL"
ffmpeg -y -loglevel error $AIN -f lavfi -i "$BASE" -filter_complex \
  "$AF${MIX}amix=inputs=$N:normalize=0,volume=1.6[voz];[$N:a]aformat=channel_layouts=stereo,volume=0.22,afade=t=out:st=$(echo "$TOTAL-1.5"|bc):d=1.5[base];[voz][base]amix=inputs=2:normalize=0,alimiter=limit=0.95[aout]" \
  -map "[aout]" -t $TOTAL -c:a aac -b:a 192k -ar 44100 "$TMP/audio.m4a"
ffmpeg -y -loglevel error -i "$TMP/video.mp4" -i "$TMP/audio.m4a" -c:v copy -c:a copy -shortest -movflags +faststart 8-reel-one.mp4
rm -rf "$TMP"
echo "listo posts/8-reel-one.mp4"
