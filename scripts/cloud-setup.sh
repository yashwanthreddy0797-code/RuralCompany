#!/usr/bin/env bash
# Idempotent setup for the RuralCompany Flutter app in a Cloud Agent VM.
# Installs the Flutter SDK (if missing), enables web support, and fetches deps.
set -euo pipefail

FLUTTER_VERSION="3.47.2"
FLUTTER_DIR="$HOME/flutter"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  echo "Installing Flutter $FLUTTER_VERSION…"
  TARBALL="flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
  URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/${TARBALL}"
  curl -L --retry 4 --retry-delay 4 -o "/tmp/${TARBALL}" "$URL"
  tar xf "/tmp/${TARBALL}" -C "$HOME"
  rm -f "/tmp/${TARBALL}"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
git config --global --add safe.directory "$FLUTTER_DIR" || true

# Persist PATH + Chrome for interactive shells / terminals.
if ! grep -q 'flutter/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/flutter/bin:$PATH"' >> "$HOME/.bashrc"
fi
if command -v google-chrome >/dev/null 2>&1 && ! grep -q 'CHROME_EXECUTABLE' "$HOME/.bashrc" 2>/dev/null; then
  echo "export CHROME_EXECUTABLE=$(command -v google-chrome)" >> "$HOME/.bashrc"
fi

flutter --disable-analytics >/dev/null 2>&1 || true
flutter config --enable-web --no-cli-animations >/dev/null 2>&1 || true

echo "Fetching Dart/Flutter dependencies…"
flutter pub get

echo "Flutter setup complete."
flutter --version
