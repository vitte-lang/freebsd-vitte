#!/bin/sh
set -eu

repo=${1:-${PKG_REPO_ROOT:-}}
[ -n "$repo" ] || { echo "Usage: sign.sh REPOSITORY_DIR" >&2; exit 2; }
: "${PKG_REPO_SIGNING_KEY:?Set PKG_REPO_SIGNING_KEY to an authorized private signing key file}"

[ "$(uname -s)" = FreeBSD ] || { echo "pkg repository signing requires FreeBSD pkg" >&2; exit 1; }
[ -s "$PKG_REPO_SIGNING_KEY" ] || { echo "Signing key is missing or empty" >&2; exit 1; }
[ -d "$repo/All" ] || { echo "Repository must contain an All/ package directory" >&2; exit 1; }

umask 022
pkg repo "$repo" "eddsa:$PKG_REPO_SIGNING_KEY"
if command -v sha256 >/dev/null 2>&1; then
	find "$repo" -type f ! -name SHA256SUMS -exec sha256 -r {} \; | sort > "$repo/SHA256SUMS"
else
	find "$repo" -type f ! -name SHA256SUMS -exec sha256sum {} \; | sort > "$repo/SHA256SUMS"
fi

printf 'Signed pkg repository metadata in %s\n' "$repo"
