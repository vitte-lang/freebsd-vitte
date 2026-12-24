#!/bin/sh
set -eu

ports_dir=${1:-}
[ -n "$ports_dir" ] || { echo "Usage: prepare-ports.sh PORTSDIR" >&2; exit 2; }
repo_root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
ports_lock=$repo_root/SOURCES/ports.lock
[ -f "$ports_lock" ] || { echo "Missing pinned Ports metadata: $ports_lock" >&2; exit 1; }

value() {
	sed -n "s/^$1=//p" "$ports_lock"
}

ports_branch=$(value ports_branch)
ports_commit=$(value ports_commit)
case "$ports_branch" in
	[0-9][0-9][0-9][0-9]Q[1-4]) ;;
	*) echo "Invalid FreeBSD Ports quarterly branch in $ports_lock" >&2; exit 1 ;;
esac
printf '%s\n' "$ports_commit" | grep -Eq '^[0-9a-f]{40}$' || {
	echo "Invalid pinned FreeBSD Ports commit in $ports_lock" >&2
	exit 1
}

mkdir -p "$ports_dir"
if [ -e "$ports_dir/.git" ]; then
	:
elif [ -n "$(ls -A "$ports_dir")" ]; then
	echo "Refusing to use a populated, unversioned Ports directory: $ports_dir" >&2
	exit 1
else
	git -C "$ports_dir" init -q
	git -C "$ports_dir" remote add origin https://github.com/freebsd/freebsd-ports.git
	git -C "$ports_dir" fetch --quiet --depth 1 origin "refs/heads/$ports_branch"
	git -C "$ports_dir" checkout --quiet --detach FETCH_HEAD
fi

actual_commit=$(git -C "$ports_dir" rev-parse HEAD)
[ "$actual_commit" = "$ports_commit" ] || {
	echo "Ports tree revision mismatch: expected $ports_commit, found $actual_commit" >&2
	exit 1
}
sparse_checkout=$(git -C "$ports_dir" config --bool core.sparseCheckout 2>/dev/null || printf false)
[ "$sparse_checkout" != true ] || {
	echo "Ports tree must be complete; sparse checkout is not supported: $ports_dir" >&2
	exit 1
}

python_default=$(awk '$1 == "PYTHON_DEFAULT?=" { print $2; exit }' "$ports_dir/Mk/bsd.default-versions.mk")
[ -n "$python_default" ] || { echo "Could not determine the pinned Ports Python default" >&2; exit 1; }
python_port=lang/python$(printf '%s' "$python_default" | tr -d '.')
for required in Mk/bsd.port.mk Mk/Uses/python.mk "$python_port/Makefile.version" devel/qbe/Makefile; do
	[ -f "$ports_dir/$required" ] || {
		echo "Incomplete Ports tree at $ports_dir: missing $required" >&2
		exit 1
	}
done

[ ! -e "$ports_dir/lang/vitte" ] || {
	echo "Refusing to overwrite existing port directory: $ports_dir/lang/vitte" >&2
	exit 1
}
mkdir -p "$ports_dir/lang"
cp -R "$repo_root/ports/lang/vitte" "$ports_dir/lang/vitte"
