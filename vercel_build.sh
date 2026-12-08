#!/usr/bin/env bash
set -euo pipefail

if ls .clothify_parts/part_* >/dev/null 2>&1; then
  cat .clothify_parts/part_* > /tmp/clothify_src.tar.gz
  tar -xzf /tmp/clothify_src.tar.gz
fi

if [ -d .clothify_overrides ]; then
  cp -r .clothify_overrides/. .
fi

if [ ! -d "$HOME/flutter" ]; then
  git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$HOME/flutter"
fi
git config --global --add safe.directory "$HOME/flutter" || true
export PATH="$HOME/flutter/bin:$PATH"

flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release \
  --dart-define=APP_MODE=admin \
  --dart-define=SUPABASE_URL="${SUPABASE_URL}" \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="${SUPABASE_PUBLISHABLE_KEY}" \
  --dart-define=REQUIRE_SUPABASE=true
