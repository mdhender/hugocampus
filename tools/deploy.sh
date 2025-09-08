#!/usr/bin/env bash
# deploy.sh - Deploy Hugo site to test or production (overlay only)

if [ $# -lt 2 ]; then
  echo "usage: tools/deploy.sh host {test|prod}"
  exit 2
fi

HOST="${1}"
TARGET="${2}"
DIST_TEST="dist/testing"
DIST_PROD="dist/production"
PUBLIC_DIR="public"
DATESTAMP=$(date +"%Y%m%d-%H%M%S")
TARFILE="site-${DATESTAMP}.tar.gz"

case "${TARGET}" in
  test)
    DIST_DIR="$DIST_TEST"
    REMOTE_PATH="/var/www/testing.hugocampus.com" ;;
  prod)
    DIST_DIR="$DIST_PROD"
    REMOTE_PATH="/var/www/hugocampus.com" ;;
  *)
    echo "❌ Error: unknown target '${TARGET}'"
    exit 2 ;;
esac

# Pre-flight checks
command -v gtar >/dev/null 2>&1 || {
  echo "❌ Error: gtar not found. Install GNU tar."
  exit 2
}
[ -d "$PUBLIC_DIR" ] || {
  echo "❌ Error: $PUBLIC_DIR folder not found. Run 'hugo' first."
  exit 2
}

# create the deployment folder on our local host
mkdir -p "$DIST_DIR"

echo "📦 Installing extract script on remote host..."
scp tools/extract.sh "${HOST}:${REMOTE_PATH}/" || {
  echo "❌ Error: failed to deploy extract script"
  exit 2
}

echo "📦 Creating tarball (overlay-safe payload)…"
gtar -czf "${DIST_DIR}/${TARFILE}" "$PUBLIC_DIR" || {
  echo "❌ Error: failed to create tarball"
  exit 2
}
echo "✅ Created tarball: ${DIST_DIR}/${TARFILE}"

echo "🚀 Uploading to ${HOST} ..."
scp "${DIST_DIR}/${TARFILE}" "${HOST}:${REMOTE_PATH}/" || {
  echo "❌ Error: failed to upload tarball"
  exit 2
}
echo "✅ Deployed tarball: ${HOST}:${REMOTE_PATH}"

echo "🛠️ Extracting on remote server (overlay, no deletions)..."
ssh "${HOST}" "${REMOTE_PATH}/extract.sh '${TARGET}' '${TARFILE}'" || {
  echo "❌ Error: failed to extract tarball"
  exit 2
}
echo "✅ Extract complete (existing files overlaid, nothing deleted)."

echo "📦 Tarball left on server at ${REMOTE_PATH}/${TARFILE}"

echo "🎉 Deployment complete!"
exit 0
