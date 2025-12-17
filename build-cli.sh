#!/usr/bin/env bash
# Script de build 100% en ligne de commande (sans ouvrir Xcode)

set -e

echo "🏗️  Building TelToVoice (CLI mode)..."

# Variables
APP_NAME="TelToVoice"
BUNDLE_ID="com.jeremiealcaraz.TelToVoice"
BUILD_DIR=".build"
APP_BUNDLE="$APP_NAME.app"
RELEASE_DIR="$BUILD_DIR/release"

# 1. Build avec Swift Package Manager
echo "📦 Compilation avec Swift Package Manager..."
swift build -c release

# Vérifier que le binaire existe
BINARY_PATH="$BUILD_DIR/release/$APP_NAME"
if [ ! -f "$BINARY_PATH" ]; then
    echo "❌ Erreur: binaire non trouvé à $BINARY_PATH"
    exit 1
fi

echo "✅ Binaire compilé: $BINARY_PATH"

# 2. Créer la structure du bundle .app
echo "📁 Création de la structure $APP_BUNDLE..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# 3. Copier le binaire
echo "📋 Copie du binaire..."
cp "$BINARY_PATH" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# 4. Créer/copier Info.plist
echo "📄 Création de Info.plist..."
cat > "$APP_BUNDLE/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>Tel to Google Voice</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2025. All rights reserved.</string>
    <key>CFBundleURLTypes</key>
    <array>
        <dict>
            <key>CFBundleURLName</key>
            <string>Telephone Number</string>
            <key>CFBundleURLSchemes</key>
            <array>
                <string>tel</string>
            </array>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
        </dict>
    </array>
    <key>LSUIElement</key>
    <false/>
</dict>
</plist>
EOF

# 5. Créer PkgInfo
echo "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

echo "✅ Build réussi: $APP_BUNDLE"
echo ""
echo "📦 Structure de l'app:"
ls -lR "$APP_BUNDLE"
echo ""

# 6. Proposer l'installation
read -p "📥 Installer dans /Applications ? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    # Supprimer l'ancienne version si elle existe
    if [ -d "/Applications/$APP_BUNDLE" ]; then
        echo "🗑️  Suppression de l'ancienne version..."
        rm -rf "/Applications/$APP_BUNDLE"
    fi

    # Copier la nouvelle version
    echo "📋 Copie vers /Applications..."
    cp -R "$APP_BUNDLE" "/Applications/"

    echo "✅ Installation réussie!"
    echo ""
    echo "🔧 Prochaines étapes:"
    echo "   1. Vérifier l'enregistrement:"
    echo "      utiluti url list tel --bundle-id"
    echo ""
    echo "   2. Définir comme handler par défaut:"
    echo "      utiluti url set tel $BUNDLE_ID"
    echo ""
    echo "   3. Tester avec:"
    echo "      open 'tel:+33123456789'"
else
    echo ""
    echo "💡 Pour installer manuellement:"
    echo "   cp -R $APP_BUNDLE /Applications/"
fi

echo ""
echo "🎉 Terminé!"
