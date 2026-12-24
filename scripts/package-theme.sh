#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bun "$ROOT/scripts/sync-theme-assets.mjs"
VERSION="$(bun -e 'console.log(JSON.parse(await Bun.file(process.argv[1]).text()).version)' "$ROOT/package.json")"
if [[ -z "$VERSION" || "$VERSION" == "undefined" ]]; then
  echo "package.json is missing a version" >&2
  exit 1
fi
DIST="$ROOT/dist"
STAGE="$DIST/janus-theme"
JAR="$DIST/janus-theme-${VERSION}.jar"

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
