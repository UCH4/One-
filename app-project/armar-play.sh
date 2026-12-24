#!/bin/bash
# Arma la versión de One para Google Play (.aab firmado, sin el aviso de versión nueva de Firebase).
# Usa el mismo número de versión que la beta y lo sube en uno.
# Uso: ./armar-play.sh
# Después se sube a mano en Play Console → Prueba cerrada → Crear versión.
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f Android/app/keystore.properties ]; then
  echo "Falta la llave de subida (Android/app/keystore.properties). Copiala desde ~/Developer/One-firma/."
  exit 1
fi

export PATH="$(dirname "$(/usr/bin/xcrun -f swift)"):$PATH"

# Play solo acepta una versión si su número es mayor que el de la anterior.
actual=$(sed -n 's/^CURRENT_PROJECT_VERSION = //p' Skip.env)
nueva=$((actual + 1))
numerar() { sed -i '' "s/^CURRENT_PROJECT_VERSION = .*/CURRENT_PROJECT_VERSION = $1/" Skip.env; }
numerar "$nueva"
trap 'numerar "$actual"; echo "No se armó. La versión sigue en $actual."' ERR INT TERM

echo "Armando la versión $nueva para Google Play..."
gradle -q -p Android bundleRelease
trap - ERR INT TERM

destino="$HOME/Desktop/One-$nueva.aab"
cp .build/Android/app/outputs/bundle/release/app-release.aab "$destino"
echo "Listo: $destino"
echo "Subila en Play Console → Prueba cerrada → Crear versión, y guardá Skip.env en git."
