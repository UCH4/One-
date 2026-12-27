#!/bin/bash
# Graba la app real en el simulador de iPhone, con datos inventados (modo demo), para publicidades.
# La app hace sola un recorrido por las pantallas (ver guionDemo en RaizView.swift).
# Como usa el código de la app, cada cambio de la app sale solo en la próxima grabación.
# Uso: ./grabar-app.sh            → marketing/video/public/app.mp4
#      ./grabar-app.sh foto       → solo abre la app en modo demo, para sacar capturas a mano
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer

NOMBRE="One Demo"
U=$(xcrun simctl list devices | /usr/bin/grep "$NOMBRE (" | /usr/bin/grep -oE '[0-9A-F-]{36}' | head -1 || true)
if [ -z "$U" ]; then
  RUNTIME=$(xcrun simctl list runtimes | /usr/bin/grep -oE 'com.apple.CoreSimulator.SimRuntime.iOS-[0-9-]+' | tail -1)
  U=$(xcrun simctl create "$NOMBRE" com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro "$RUNTIME")
fi
xcrun simctl boot "$U" 2>/dev/null || true
# Abre la ventana del simulador para mirar (no hace falta para grabar).
open -a "$DEVELOPER_DIR/Applications/Simulator.app" --args -CurrentDeviceUDID "$U" 2>/dev/null || true

echo "Compilando la app para el simulador..."
(cd app-project/Darwin && xcodebuild -project LoginSwift.xcodeproj -scheme "LoginSwift App" -configuration Debug \
  -destination "id=$U" -derivedDataPath "$HOME/Library/Caches/one-sim" SKIP_ACTION=none build -quiet)
APP="$HOME/Library/Caches/one-sim/Build/Products/Debug-iphonesimulator/LoginSwift.app"
BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
xcrun simctl install "$U" "$APP"
# Barra de arriba prolija: la hora real (para que coincida con los partidos), batería llena, buena señal.
xcrun simctl status_bar "$U" override --time "$(date +%H:%M)" --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl terminate "$U" "$BID" 2>/dev/null || true

if [ "${1:-}" = "foto" ]; then
  xcrun simctl launch "$U" "$BID" -demo > /dev/null
  echo "Listo: la app está abierta en modo demo."
  exit 0
fi

SALIDA="marketing/video/public/app.mp4"
ARGS="-demoGuion"; DURA=34
# ./grabar-app.sh torneo → recorrido de torneos (semis y campeón) en marketing/video/public/torneo.mp4
if [ "${1:-}" = "revancha" ]; then SALIDA="marketing/video/public/revancha.mp4"; ARGS="-demoRevancha"; DURA=42; fi
if [ "${1:-}" = "falta1" ]; then SALIDA="marketing/video/public/falta1.mp4"; ARGS="-demoFalta1"; DURA=58; fi
if [ "${1:-}" = "torneo" ]; then SALIDA="marketing/video/public/torneo.mp4"; ARGS="-demoTorneo"; DURA=42; fi
xcrun simctl io "$U" recordVideo --codec=h264 --force "$SALIDA" > /dev/null 2>&1 &
GRABADOR=$!
sleep 2
xcrun simctl launch "$U" "$BID" -demo $ARGS > /dev/null
echo "Grabando el recorrido (unos $DURA segundos)..."
sleep $DURA
kill -INT "$GRABADOR"
wait "$GRABADOR" 2>/dev/null || true
echo "Listo: $SALIDA"
