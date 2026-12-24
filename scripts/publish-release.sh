#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(bun -e 'console.log(JSON.parse(await Bun.file(process.argv[1]).text()).version)' "$ROOT/package.json")"
JAR="$ROOT/dist/janus-theme-${VERSION}.jar"
REPOSITORY="${GITHUB_REPOSITORY:-janus-iam/keycloak-theme}"
TAG="v${VERSION}"
TOKEN="${GITHUB_TOKEN:-${GH_TOKEN:-}}"

if [[ -z "$VERSION" || "$VERSION" == "undefined" ]]; then
  echo "package.json is missing a version" >&2
  exit 1
fi

if [[ ! -f "$JAR" ]]; then
  echo "Missing $JAR. Run bun run package first." >&2
  exit 1
fi

if [[ -z "$TOKEN" ]]; then
  echo "GITHUB_TOKEN is required to publish a GitHub Release" >&2
  exit 1
fi

export GH_TOKEN="$TOKEN"

if gh release view "$TAG" --repo "$REPOSITORY" >/dev/null 2>&1; then
  echo "Release ${TAG} already exists on ${REPOSITORY}"
  exit 0
fi

NOTES="$(cat <<EOF
Janus Keycloak theme JAR for version ${VERSION}.

Download without a GitHub token:

\`\`\`bash
curl -L -o janus-theme-${VERSION}.jar \\
  https://github.com/${REPOSITORY}/releases/download/${TAG}/janus-theme-${VERSION}.jar
cp janus-theme-${VERSION}.jar "\$KEYCLOAK_HOME/providers/"
\`\`\`
EOF
)"

CREATE_ARGS=(
  "$TAG"
  "$JAR"
  --repo "$REPOSITORY"
  --title "$TAG"
  --notes "$NOTES"
)

if [[ -n "${GITHUB_SHA:-}" ]]; then
  CREATE_ARGS+=(--target "$GITHUB_SHA")
fi

gh release create "${CREATE_ARGS[@]}"

echo "Published ${JAR##*/} to https://github.com/${REPOSITORY}/releases/tag/${TAG}"
