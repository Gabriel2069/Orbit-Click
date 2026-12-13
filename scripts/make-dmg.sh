#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Resources/Info.plist)"
DMG="build/OrbitClick-$VERSION.dmg"
STAGING=build/dmg
if [ "${1:-}" != "package-only" ]; then
    ./scripts/build.sh
fi
rm -rf "$STAGING" "$DMG"
mkdir -p "$STAGING"
ditto build/MagicClick.app "$STAGING/MagicClick.app"
ln -s /Applications "$STAGING/Applications"
cat > "$STAGING/Como abrir Orbit Click.txt" <<'TEXT'
Orbit Click · utilitário gratuito para Magic Mouse.

1. Arraste o app para Aplicativos ou ~/Applications (pasta do usuário).
2. Abra o aplicativo. Se o macOS bloquear, confira a origem e autorize
   em Ajustes do Sistema > Privacidade e Segurança.
3. Autorize Acessibilidade.
4. Próximas versões: Buscar atualizações no menu.

Assinatura ad hoc, sem notarização. Uma nova versão pode exigir
nova autorização de Acessibilidade.
Código: https://github.com/Gabriel2069/Orbit-Click
TEXT
hdiutil create -volname "Orbit Click $VERSION" -srcfolder "$STAGING" -ov -format UDZO "$DMG"
rm -rf "$STAGING"
