#!/bin/sh
set -eu

if [ "$(uname -s)" != FreeBSD ]; then
	printf '%s\n' "build.sh requires a native FreeBSD host; Linux is not a FreeBSD validation." >&2
	exit 1
fi

: "${PORTSDIR:?Set PORTSDIR to a FreeBSD Ports tree with the Vitte port overlaid}"
port_dir=$PORTSDIR/lang/vitte
[ -f "$PORTSDIR/Mk/bsd.port.mk" ] || { echo "Missing Ports framework at $PORTSDIR/Mk/bsd.port.mk" >&2; exit 1; }
[ -f "$port_dir/Makefile" ] || { echo "Missing overlaid Vitte port at $port_dir" >&2; exit 1; }

export BATCH=yes
export LICENSES_ACCEPTED="GPLv3 VFPL"
mkdir -p "$PORTSDIR/packages/All"
make -C "$port_dir" package
