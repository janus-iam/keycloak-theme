#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(bun -e 'console.log(JSON.parse(await Bun.file(process.argv[1]).text()).version)' "$ROOT/package.json")"
JAR="$ROOT/dist/janus-theme-${VERSION}.jar"
GROUP_ID="iam.janus"
ARTIFACT_ID="keycloak-theme"
REPOSITORY="${GITHUB_REPOSITORY:-janus-iam/keycloak-theme}"
TOKEN="${GITHUB_TOKEN:-}"

if [[ -z "$VERSION" || "$VERSION" == "undefined" ]]; then
  echo "package.json is missing a version" >&2
  exit 1
fi

if [[ ! -f "$JAR" ]]; then
  echo "Missing $JAR. Run bun run package first." >&2
  exit 1
fi

if [[ -z "$TOKEN" ]]; then
  echo "GITHUB_TOKEN is required to publish to GitHub Packages" >&2
  exit 1
fi

OWNER="${REPOSITORY%%/*}"
PACKAGE_NAME="${GROUP_ID}.${ARTIFACT_ID}"
VERSIONS_JSON="$(mktemp)"
HTTP_CODE="$(
  curl -sS -o "$VERSIONS_JSON" -w "%{http_code}" \
    -H "Authorization: Bearer ${TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    "https://api.github.com/orgs/${OWNER}/packages/maven/${PACKAGE_NAME}/versions"
)"

if [[ "$HTTP_CODE" == "200" ]] && bun -e '
  const versions = JSON.parse(await Bun.file(process.argv[1]).text());
  const version = process.argv[2];
  process.exit(Array.isArray(versions) && versions.some((entry) => entry.name === version) ? 0 : 1);
' "$VERSIONS_JSON" "$VERSION"; then
  rm -f "$VERSIONS_JSON"
  echo "${GROUP_ID}:${ARTIFACT_ID}:${VERSION} is already published to GitHub Packages"
  exit 0
fi
rm -f "$VERSIONS_JSON"

SETTINGS="$(mktemp)"
trap 'rm -f "$SETTINGS"' EXIT

cat > "$SETTINGS" <<EOF
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0">
  <servers>
    <server>
      <id>github</id>
      <username>${GITHUB_ACTOR:-github-actions}</username>
      <password>${TOKEN}</password>
    </server>
  </servers>
</settings>
EOF

mvn --batch-mode deploy:deploy-file \
  --settings "$SETTINGS" \
  -DgroupId="$GROUP_ID" \
  -DartifactId="$ARTIFACT_ID" \
  -Dversion="$VERSION" \
  -Dpackaging=jar \
  -Dfile="$JAR" \
  -DrepositoryId=github \
  -Durl="https://maven.pkg.github.com/${REPOSITORY}" \
  -DgeneratePom=true

echo "Published ${GROUP_ID}:${ARTIFACT_ID}:${VERSION} to https://maven.pkg.github.com/${REPOSITORY}"
