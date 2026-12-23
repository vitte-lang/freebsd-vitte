#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)

[ "$(uname -s)" = FreeBSD ] || { echo "test.sh requires a native FreeBSD VM" >&2; exit 1; }

if [ -z "${PORTSDIR:-}" ]; then
	PORTSDIR=$(mktemp -d "${TMPDIR:-/tmp}/vitte-freebsd-ports.XXXXXX")
	export PORTSDIR
fi
if [ ! -f "$PORTSDIR/lang/vitte/Makefile" ]; then
	"$script_dir/prepare-ports.sh" "$PORTSDIR"
fi
port_dir=$PORTSDIR/lang/vitte

pkg install -y portlint portfmt
git config --global --add safe.directory "$repo_root"
export DEVELOPER=yes
portlint -AC "$repo_root/ports/lang/vitte"
portclippy "$repo_root/ports/lang/vitte/Makefile"

export BATCH=yes
export LICENSES_ACCEPTED="GPLv3 VFPL"
mkdir -p "$PORTSDIR/packages/All"
make -C "$port_dir" test
make -C "$port_dir" install package

package=$(find "$PORTSDIR/packages/All" -type f -name 'vitte-*.pkg' -print | sort | tail -n 1)
[ -n "$package" ] || { echo "No package was produced" >&2; exit 1; }
pkg delete -y vitte
pkg add "$package"
pkg check -s vitte
pkg info -e vitte
vitte --version
vittec --version
vitte doctor
output=$(vitte run "$repo_root/tests/hello.vit")
[ "$output" = "freebsd-vitte-smoke" ] || {
	printf 'Unexpected compiler output: %s\n' "$output" >&2
	exit 1
}
pkg delete -y vitte
if pkg info -e vitte >/dev/null 2>&1; then
	echo "Vitte remained installed after package deletion" >&2
	exit 1
fi
printf '%s\n' "FreeBSD package installation, compile/run, integrity, and removal tests passed."
