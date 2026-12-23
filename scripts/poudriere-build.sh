#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
: "${POUDRIERE_JAIL:?Set POUDRIERE_JAIL to a configured target jail}"
: "${POUDRIERE_PORTS_TREE:?Set POUDRIERE_PORTS_TREE to a configured ports tree}"
[ "$(uname -s)" = FreeBSD ] || { echo "Poudriere builds require FreeBSD" >&2; exit 1; }
command -v poudriere >/dev/null 2>&1 || { echo "poudriere is not installed" >&2; exit 1; }
ports_tree=${POUDRIERE_PORTS_DIR:-/usr/local/poudriere/ports/$POUDRIERE_PORTS_TREE}
[ -f "$ports_tree/lang/vitte/Makefile" ] || { echo "Missing Vitte overlay in Poudriere ports tree: $ports_tree" >&2; exit 1; }

export LICENSES_ACCEPTED="GPLv3 VFPL"
poudriere bulk -j "$POUDRIERE_JAIL" -p "$POUDRIERE_PORTS_TREE" -f "$repo_root/poudriere/pkglist"

packages="/usr/local/poudriere/data/packages/${POUDRIERE_JAIL}-${POUDRIERE_PORTS_TREE}"
[ -d "$packages/All" ] || { echo "Poudriere did not create $packages/All" >&2; exit 1; }
find "$packages/All" -type f -name 'vitte-*.pkg' -print | grep -q . || {
	echo "Poudriere output does not contain a Vitte package" >&2
	exit 1
}
printf 'Poudriere package repository: %s\n' "$packages"
