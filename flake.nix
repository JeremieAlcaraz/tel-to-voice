{
  description = "Expérimentation Tel to Google Voice - App proxy macOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # Importer base-dx.nix avec packages supplémentaires
        baseDx = import ../base-dx.nix {
          inherit pkgs;
          extraPackages = with pkgs; [
            # Pour macOS Swift development, Xcode est requis (installation manuelle)
            # Outils utiles pour le développement
            utiluti  # Pour gérer les URL handlers
          ];
        };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = baseDx.packages;
          shellHook = ''
            ${baseDx.shellHook}

            echo "🍎 Tel to Google Voice - Environnement de développement"
            echo ""
            echo "📋 Prérequis:"
            echo "   - Xcode doit être installé (https://developer.apple.com/xcode/)"
            echo "   - Ouvrir le projet avec: open TelToVoice.xcodeproj (après création)"
            echo ""
            echo "🔧 Outils disponibles:"
            echo "   - utiluti: Gérer les URL handlers macOS"
            echo ""
            echo "📖 Voir README.md pour les instructions de build et installation"
            echo ""

            exec nu --env-config "$NU_ENV_FILE" --config "$NU_CONFIG_FILE"
          '';
        };
      }
    );
}
