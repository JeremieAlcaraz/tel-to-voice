.PHONY: help build install test clean config

help:
	@echo "📱 TelToVoice - Makefile"
	@echo ""
	@echo "Commandes disponibles:"
	@echo "  make build    - Compiler l'app (100% en ligne de commande, pas besoin de Xcode)"
	@echo "  make install  - Installer l'app dans /Applications"
	@echo "  make config   - Configurer comme handler tel: par défaut"
	@echo "  make test     - Tester l'app avec un numéro exemple"
	@echo "  make clean    - Nettoyer les fichiers de build"
	@echo ""
	@echo "🚀 Quick start:"
	@echo "  make build && make install && make config && make test"

build:
	@./build-cli.sh

install:
	@if [ ! -d "TelToVoice.app" ]; then \
		echo "❌ App non trouvée. Lancez: make build"; \
		exit 1; \
	fi
	@echo "📥 Installation dans /Applications..."
	@rm -rf /Applications/TelToVoice.app
	@cp -R TelToVoice.app /Applications/
	@echo "🧹 Nettoyage du build local pour éviter les doublons..."
	@rm -rf TelToVoice.app
	@echo "🔄 Réenregistrement auprès de Launch Services..."
	@/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f /Applications/TelToVoice.app
	@echo "✅ Installé!"

config:
	@echo "🔧 Configuration du handler tel:..."
	@utiluti url set tel com.jeremiealcaraz.TelToVoice
	@echo "✅ Configuré!"
	@echo ""
	@echo "Vérification:"
	@utiluti url list tel --bundle-id

test:
	@echo "🧪 Test de l'app avec tel:+33123456789"
	@open "tel:+33123456789"

clean:
	@echo "🗑️  Nettoyage..."
	@rm -rf .build/
	@rm -rf TelToVoice.app
	@echo "✅ Nettoyé!"
