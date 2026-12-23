#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
output=${1:?Usage: publish-matrix.sh OUTPUT_ROOT}
: "${POUDRIERE_PORTS_TREE:?Set POUDRIERE_PORTS_TREE to a configured ports tree}"
: "${POUDRIERE_TARGETS:?Set POUDRIERE_TARGETS to comma-separated ABI=jail pairs}"
: "${FREEBSD_REPO_SIGNING_KEY:?Missing authorized repository signing key}"
: "${FREEBSD_REPO_PUBLIC_KEY:?Missing repository public key}"

[ "$(uname -s)" = FreeBSD ] || { echo "Publishing requires a FreeBSD Poudriere host" >&2; exit 1; }
printf '%s\n' "$POUDRIERE_TARGETS" | grep -Eq '^FreeBSD:[0-9]+:(amd64|aarch64)=[A-Za-z0-9._-]+(,FreeBSD:[0-9]+:(amd64|aarch64)=[A-Za-z0-9._-]+)*$' || {
	echo "Targets must be comma-separated FreeBSD:major:arch=jail pairs" >&2
	exit 1
}

tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/vitte-publish.XXXXXX")
trap 'rm -rf "$tmp_dir"' EXIT HUP INT TERM
umask 077
printf '%s\n' "$FREEBSD_REPO_SIGNING_KEY" > "$tmp_dir/repo.key"
umask 022
printf '%s\n' "$FREEBSD_REPO_PUBLIC_KEY" > "$tmp_dir/repo.pub"
chmod 0600 "$tmp_dir/repo.key"
chmod 0644 "$tmp_dir/repo.pub"

mkdir -p "$output/keys"
cp "$tmp_dir/repo.pub" "$output/keys/vitte.pub"
old_ifs=$IFS
IFS=,
for entry in $POUDRIERE_TARGETS; do
	IFS=$old_ifs
	abi=${entry%%=*}
	jail=${entry#*=}
	case "$abi" in
		FreeBSD:*:amd64|FreeBSD:*:aarch64) ;;
		*) echo "Unsupported ABI: $abi" >&2; exit 1 ;;
	esac
	case "$jail" in
		""|*[!A-Za-z0-9._-]*) echo "Invalid Poudriere jail name: $jail" >&2; exit 1 ;;
	esac

	POUDRIERE_JAIL=$jail \
		POUDRIERE_PORTS_TREE="$POUDRIERE_PORTS_TREE" \
		"$script_dir/poudriere-build.sh"
	abi_packages="/usr/local/poudriere/data/packages/${jail}-${POUDRIERE_PORTS_TREE}"
	PKG_REPO_SOURCE="$abi_packages" \
		PKG_REPO_ROOT="$output/$abi" \
		PKG_REPO_SIGNING_KEY="$tmp_dir/repo.key" \
		PKG_REPO_PUBLIC_KEY="$tmp_dir/repo.pub" \
		"$script_dir/publish.sh"
	IFS=,
done
IFS=$old_ifs

mkdir -p "$output"
cp "$script_dir/../repositories/Vitte.conf.example" "$output/Vitte.conf.example"
