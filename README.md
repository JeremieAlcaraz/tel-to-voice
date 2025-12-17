# Tel to Google Voice

App proxy macOS ultra-légère pour rediriger automatiquement les liens `tel:` vers Google Voice.

**✨ 100% en ligne de commande - Pas besoin de Xcode !**

## 🎯 Objectif

Quand vous cliquez sur un numéro de téléphone (`tel:`) depuis **n'importe quelle app** (Notion Desktop, Slack, Mail, etc.), l'app ouvre automatiquement Google Voice dans votre navigateur au lieu de l'app Téléphone macOS.

## ❓ Pourquoi cette app ?

### Le Problème

- **Google Voice** fonctionne dans le navigateur et utilise un "protocol handler" navigateur
- **Notion Desktop** (et autres apps Electron) envoient les liens `tel:` directement à macOS (LaunchServices)
- macOS utilise le handler système de `tel:` configuré, qui par défaut est l'app Téléphone (`com.apple.mobilephone`)
- Les navigateurs (Chrome, Safari) ne s'enregistrent **pas** comme candidats pour le scheme `tel:` au niveau système

### Vérification

```bash
utiluti url list tel --bundle-id
# Résultat typique: com.apple.mobilephone (aucun autre candidat)
```

Impossible de définir Chrome/Safari comme handler `tel:` car ils ne sont pas candidats LaunchServices.

### La Solution

Créer une **app proxy macOS** qui :
1. S'enregistre comme handler du scheme `tel:`
2. Intercepte les URLs `tel:+33123456789`
3. Extrait le numéro et construit l'URL Google Voice
4. Ouvre cette URL dans le navigateur par défaut
5. Se ferme automatiquement

## 🏗️ Architecture

```
Notion/Slack/Mail
    ↓ clic sur tel:+33...
macOS LaunchServices
    ↓ détecte le handler tel:
TelToVoice.app (cette app)
    ↓ extrait le numéro
    ↓ construit https://voice.google.com/u/0/calls?a=nc,+33...
Navigateur par défaut
    ↓ Google Voice s'ouvre
Appel via Google Voice
```

## 📦 Installation

### Prérequis

- macOS 13.0+ (Ventura ou plus récent)
- Command Line Tools installées : `xcode-select --install`
- `utiluti` pour gérer les URL handlers (disponible via Nix dans ce projet)

**Pas besoin de Xcode !** Tout se fait en ligne de commande.

### Installation rapide (2 minutes)

```bash
# One-liner : build + install + configure + test
make build && make install && make config && make test
```

### Installation détaillée

#### 1. Build l'app (30 sec)

```bash
make build
```

Compile l'app avec Swift Package Manager et crée le bundle `.app`.

#### 2. Installer (10 sec)

```bash
make install
```

Copie l'app dans `/Applications/`.

#### 3. Configurer comme handler par défaut (10 sec)

```bash
make config
```

Définit l'app comme handler pour les liens `tel:`.

#### 4. Tester (10 sec)

```bash
make test
```

Ou depuis n'importe quelle app:
1. Ouvrir Notion/Notes/Slack
2. Créer un lien `tel:+33123456789`
3. Cliquer dessus
4. **Google Voice s'ouvre dans le navigateur** 🎉

## 🔧 Configuration

### Modifier le Bundle Identifier

Si vous voulez utiliser votre propre identifiant :

1. Dans `Info.plist`, changer :
   ```xml
   <key>CFBundleIdentifier</key>
   <string>com.votre-nom.TelToVoice</string>
   ```

2. Dans Xcode, **Target > Signing & Capabilities** :
   - Bundle Identifier: `com.votre-nom.TelToVoice`

3. Puis utiliser ce nouvel identifiant avec `utiluti` :
   ```bash
   utiluti url set tel com.votre-nom.TelToVoice
   ```

### Personnaliser l'URL Google Voice

Dans `TelToVoiceApp.swift`, fonction `handleTelURL()`, modifier :

```swift
// Utiliser un autre compte Google Voice (u/1, u/2, etc.)
let googleVoiceURL = "https://voice.google.com/u/1/calls?a=nc,\(phoneNumber)"

// Ou utiliser un autre format si Google change l'API
```

## 🧪 Développement

### Structure du Projet

Le projet utilise **Swift Package Manager** :
- `Package.swift` : Configuration du package
- `Sources/TelToVoice/main.swift` : Code source de l'app
- `build-cli.sh` : Script de build automatique qui crée le bundle `.app`

### Build manuel

```bash
# Build avec Swift Package Manager
swift build -c release

# Le binaire sera dans .build/release/TelToVoice
```

### Environnement Nix

Ce projet utilise Nix Flakes pour l'environnement de développement :

```bash
# Activer l'environnement
nix develop

# Ou avec direnv
echo "use flake" > .envrc
direnv allow
```

L'environnement fournit :
- Tous les outils de base (nushell, bat, ripgrep, etc.)
- `utiluti` pour gérer les URL handlers

### Debugging

Pour voir les logs de l'app :

```bash
# Lancer l'app depuis le terminal pour voir les logs
/Applications/TelToVoice.app/Contents/MacOS/TelToVoice
```

Pour tester manuellement un lien `tel:` :

```bash
open "tel:+33123456789"
```

### Structure du Bundle .app

```
TelToVoice.app/
├── Contents/
    ├── MacOS/
    │   └── TelToVoice (binaire exécutable)
    ├── Info.plist (configuration du bundle et URL schemes)
    └── PkgInfo
```

## 🎨 Interface

L'app a une interface minimale qui :
- S'affiche brièvement lors du premier lancement
- Explique comment l'utiliser
- Montre les instructions d'installation
- Se ferme automatiquement après avoir géré un lien `tel:`

L'interface n'est **pas nécessaire** pour le fonctionnement - elle sert uniquement de référence.

## 🚀 Améliorations Possibles

- [ ] Ajouter une icône personnalisée
- [ ] Gérer plusieurs services VoIP (Skype, WhatsApp, etc.) avec un menu de sélection
- [ ] Ajouter des préférences système (System Preferences pane)
- [ ] Logs des appels passés
- [ ] Support du format international automatique

## 📄 Licence

Projet personnel - Libre d'utilisation et modification.

## 🙏 Ressources

- [Apple URL Scheme Reference](https://developer.apple.com/library/archive/featuredarticles/iPhoneURLScheme_Reference/)
- [Google Voice](https://voice.google.com)
- [utiluti - macOS URL handler management](https://github.com/egmontkob/utiluti)
