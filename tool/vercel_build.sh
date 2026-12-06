#!/usr/bin/env bash
# Compilation de la version web de PharmaGest sur Vercel.
#
# Vercel ne fournit pas Flutter : ce script le télécharge (même version que
# celle utilisée en développement), puis lance `flutter build web`.
#
# Configuration : variables d'environnement du projet Vercel
# (Settings > Environment Variables), valeurs PUBLIQUES uniquement :
#   SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, LICENCE_CLE_PUBLIQUE
# Sans elles, le site fonctionne sans serveur (comme construire.ps1 sans
# config/production.json).
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"
FLUTTER_DIR="$HOME/flutter"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo "== Téléchargement de Flutter $FLUTTER_VERSION =="
  git clone --depth 1 --branch "$FLUTTER_VERSION" \
    https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
export PATH="$FLUTTER_DIR/bin:$PATH"

flutter config --no-analytics >/dev/null
flutter --version

DEFINES=()
for nom in SUPABASE_URL SUPABASE_PUBLISHABLE_KEY LICENCE_CLE_PUBLIQUE; do
  if [ -n "${!nom:-}" ]; then
    DEFINES+=("--dart-define=$nom=${!nom}")
  else
    echo "Avertissement : $nom non défini dans Vercel."
  fi
done

flutter pub get
flutter build web --release "${DEFINES[@]}"
