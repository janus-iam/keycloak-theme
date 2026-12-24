#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bun "$ROOT/scripts/sync-theme-assets.mjs"
DIST="$ROOT/dist"
STAGE="$DIST/janus-theme"
JAR="$DIST/janus-theme.jar"

rm -rf "$STAGE"
mkdir -p "$STAGE/META-INF" "$STAGE/theme"

cp -R "$ROOT/themes/janus" "$STAGE/theme/janus"

cat > "$STAGE/META-INF/keycloak-themes.json" <<'EOF'
{
  "themes": [{
    "name": "janus",
    "types": ["login", "account", "admin", "email", "welcome"]
  }]
}
EOF

rm -f "$JAR"
(
  cd "$STAGE"
  jar cf "$JAR" META-INF theme
)

echo "Wrote $JAR"
