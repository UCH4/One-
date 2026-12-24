#!/bin/bash
# Compila One y la instala en el iPhone conectado por cable (o por la misma wifi, si ya se usó con cable).
# Con la cuenta gratis de Apple, la app deja de abrir a los 7 días: se vuelve a correr esto.
# Uso: ./instalar-iphone.sh
set -euo pipefail
cd "$(dirname "$0")/Darwin"

# El primer iPhone físico que aparezca.
telefono=$(xcrun devicectl list devices 2>/dev/null | awk '/iPhone/ && /physical/ && /available/ {for (i=1;i<=NF;i++) if ($i ~ /^[0-9A-F]{8}-[0-9A-F]{16}$/) print $i}' | head -1)
if [ -z "$telefono" ]; then
  echo "No encuentro el iPhone. Conectalo con el cable, desbloquealo y tocá \"Confiar\"."
  exit 1
fi
# El equipo sale del certificado de desarrollo de la Mac.
equipo=$(security find-certificate -c "Apple Development" -p | openssl x509 -noout -subject | sed -n 's/.*OU *= *\([A-Z0-9]*\).*/\1/p')
# En Caches y no en la carpeta temporal: macOS borra a medias la temporal y la compilación se rompe.
carpeta="$HOME/Library/Caches/one-iphone"

echo "Compilando para el iPhone..."
xcodebuild -project LoginSwift.xcodeproj -scheme "LoginSwift App" -configuration Debug \
  -destination "id=$telefono" -derivedDataPath "$carpeta" -allowProvisioningUpdates \
  DEVELOPMENT_TEAM="$equipo" CODE_SIGNING_REQUIRED=YES CODE_SIGN_STYLE=Automatic SKIP_ACTION=none \
  build -quiet
echo "Instalando..."
xcrun devicectl device install app --device "$telefono" "$carpeta/Build/Products/Debug-iphoneos/LoginSwift.app" > /dev/null
echo "Listo: One quedó instalada en el iPhone."
