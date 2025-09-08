#!/bin/bash
# extract.sh - Extract web site files on test or production (overlay only)

if [ $# -lt 2 ]; then
  echo '..❌ usage: extract.sh {test|prod} tarball_name'
  exit 2
fi

TARGET="${1}"
TARFILE="${2}"
case "${TARGET}" in
  test)
    cd /var/www/testing.hugocampus.com || exit 2 ;;
  prod)
    cd /var/www/hugocampus.com || exit 2 ;;
  *)
    echo "..❌ error: unknown target '${TARGET}'"
    exit 2 ;;
esac

if [ ! -f "${TARFILE}" ]; then
  echo "..❌ error: '${TARFILE}' does not exist on remote host"
  exit 2
fi

echo "..🛠️ extracting tarball (overlay, no deletions)..."
tar --overwrite --no-same-owner -xzf "${TARFILE}" || {
  echo "..❌ error: extract failed!"
  exit 2
}

echo "..✅ extract complete (existing files overlaid, nothing deleted)."

exit 0
