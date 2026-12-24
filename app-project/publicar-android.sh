#!/bin/bash
# Compila la beta de Android, la sube a Firebase App Distribution y avisa a los testers.
# Uso: ./publicar-android.sh "Qué cambió en esta versión"
set -euo pipefail
cd "$(dirname "$0")"

notas="${1:-}"
if [ -z "$notas" ]; then
  echo 'Falta contar qué cambió: ./publicar-android.sh "Arreglamos el mapa"'
  exit 1
fi

export PATH="$(dirname "$(/usr/bin/xcrun -f swift)"):$PATH"
config=Android/app/google-services.json
proyecto=$(plutil -extract project_info.project_id raw "$config")
app=$(plutil -extract client.0.client_info.mobilesdk_app_id raw "$config")

# Android solo actualiza si el número de versión sube.
actual=$(sed -n 's/^CURRENT_PROJECT_VERSION = //p' Skip.env)
nueva=$((actual + 1))
numerar() { sed -i '' "s/^CURRENT_PROJECT_VERSION = .*/CURRENT_PROJECT_VERSION = $1/" Skip.env; }
numerar "$nueva"
# Si algo falla, el número vuelve a como estaba.
trap 'numerar "$actual"; echo "No se publicó. La versión sigue en $actual."' ERR INT TERM

echo "Compilando la versión $nueva..."
# "beta": optimizada como la de Play (más fluida y la mitad de pesada), firmada con la llave de siempre.
gradle -q -p Android assembleBeta -Pbeta
firebase appdistribution:distribute .build/Android/app/outputs/apk/beta/app-beta.apk \
  --project "$proyecto" --app "$app" --groups amigos,testing --release-notes "$notas"

trap - ERR INT TERM
echo "Listo: versión $nueva publicada."
