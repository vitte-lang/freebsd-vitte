#!/bin/sh
set -eu

ports_dir=${1:-${PORTSDIR:-}}
[ -n "$ports_dir" ] || { echo "Usage: collect-package.sh PORTSDIR" >&2; exit 2; }

abi=$(pkg -vv | awk -F '"' '/^[[:space:]]*ABI =/ { print $2; exit }')
[ -n "$abi" ] || { echo "Unable to determine pkg ABI" >&2; exit 1; }
package=$(find "$ports_dir/packages/All" -type f -name 'vitte-*.pkg' -print | sort | tail -n 1)
[ -n "$package" ] || { echo "No built Vitte package found under $ports_dir/packages/All" >&2; exit 1; }

out=${GITHUB_WORKSPACE:-$(pwd)}/artifacts
mkdir -p "$out/$abi/All"
cp "$package" "$out/$abi/All/"
printf '%s\n' "$abi" > "$out/$abi/ABI"
