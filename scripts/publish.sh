#!/bin/sh
set -eu

: "${PKG_REPO_SOURCE:?Set PKG_REPO_SOURCE to a Poudriere package repository}"
: "${PKG_REPO_ROOT:?Set PKG_REPO_ROOT to the output repository directory}"
: "${PKG_REPO_SIGNING_KEY:?Set PKG_REPO_SIGNING_KEY to an authorized private signing key file}"
: "${PKG_REPO_PUBLIC_KEY:?Set PKG_REPO_PUBLIC_KEY to the matching public key file}"

[ "$(uname -s)" = FreeBSD ] || { echo "Repository signing must run on FreeBSD" >&2; exit 1; }
[ -d "$PKG_REPO_SOURCE/All" ] || { echo "Expected Poudriere package directory: $PKG_REPO_SOURCE/All" >&2; exit 1; }
[ -s "$PKG_REPO_SIGNING_KEY" ] || { echo "Signing key is missing or empty" >&2; exit 1; }
[ -s "$PKG_REPO_PUBLIC_KEY" ] || { echo "Public key is missing or empty" >&2; exit 1; }

mkdir -p "$PKG_REPO_ROOT/All" "$PKG_REPO_ROOT/keys"
found=no
for package in "$PKG_REPO_SOURCE"/All/*.pkg; do
	[ -f "$package" ] || continue
	cp "$package" "$PKG_REPO_ROOT/All/"
	found=yes
done
[ "$found" = yes ] || { echo "No package files in $PKG_REPO_SOURCE/All" >&2; exit 1; }
install -m 0644 "$PKG_REPO_PUBLIC_KEY" "$PKG_REPO_ROOT/keys/vitte.pub"
PKG_REPO_ROOT="$PKG_REPO_ROOT" PKG_REPO_SIGNING_KEY="$PKG_REPO_SIGNING_KEY" \
	"$(dirname -- "$0")/sign.sh"

printf 'Signed repository generated at %s\n' "$PKG_REPO_ROOT"
