#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bun "$ROOT/scripts/sync-theme-assets.mjs"
KC_VERSION="${KC_VERSION:-26.8.4}"
KC_HOME="${KEYCLOAK_HOME:-$ROOT/.keycloak/keycloak-$KC_VERSION}"

if [[ ! -x "$KC_HOME/bin/kc.sh" ]]; then
  mkdir -p "$ROOT/.keycloak"
  ARCHIVE="$ROOT/.keycloak/keycloak-$KC_VERSION.tar.gz"
  if [[ ! -f "$ARCHIVE" ]]; then
    echo "Downloading Keycloak $KC_VERSION..."
    curl -fsSL -o "$ARCHIVE" "https://github.com/keycloak/keycloak/releases/download/$KC_VERSION/keycloak-$KC_VERSION.tar.gz"
  fi
  tar -xzf "$ARCHIVE" -C "$ROOT/.keycloak"
fi

mkdir -p "$KC_HOME/themes" "$KC_HOME/data/import"
rm -rf "$KC_HOME/themes/janus"
cp -R "$ROOT/themes/janus" "$KC_HOME/themes/janus"
cp "$ROOT/dev/janus-realm.json" "$KC_HOME/data/import/janus-realm.json"

export KC_BOOTSTRAP_ADMIN_USERNAME="${KC_BOOTSTRAP_ADMIN_USERNAME:-admin}"
export KC_BOOTSTRAP_ADMIN_PASSWORD="${KC_BOOTSTRAP_ADMIN_PASSWORD:-admin}"

echo "Starting Keycloak on http://localhost:8080"
echo "Admin console: http://localhost:8080/admin  (admin / admin)"
echo "Login theme:   http://localhost:8080/realms/janus/account"
exec "$KC_HOME/bin/kc.sh" start-dev --import-realm --http-port=8080 --spi-theme-static-max-age=-1 --spi-theme-cache-themes=false --spi-theme-cache-templates=false
