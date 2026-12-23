#!/bin/sh
set -eu

ports_dir=${1:-}
[ -n "$ports_dir" ] || { echo "Usage: prepare-ports.sh PORTSDIR" >&2; exit 2; }
repo_root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)

if [ ! -f "$ports_dir/Mk/bsd.port.mk" ]; then
	git clone --depth 1 --filter=blob:none --sparse https://github.com/freebsd/freebsd-ports.git "$ports_dir"
	git -C "$ports_dir" sparse-checkout set Mk devel/qbe
fi

[ ! -e "$ports_dir/lang/vitte" ] || {
	echo "Refusing to overwrite existing port directory: $ports_dir/lang/vitte" >&2
	exit 1
}
mkdir -p "$ports_dir/lang"
cp -R "$repo_root/ports/lang/vitte" "$ports_dir/lang/vitte"
