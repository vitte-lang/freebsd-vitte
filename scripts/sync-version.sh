#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH='' cd -- "$script_dir/.." && pwd)
tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/vitte-freebsd-sync.XXXXXX")
trap 'rm -rf "$tmp_dir"' EXIT HUP INT TERM

commit=$(git ls-remote https://github.com/vitte-lang/vitte.git HEAD | awk 'NR == 1 { print $1 }')
[ "${#commit}" -eq 40 ] || { echo "Could not resolve upstream main commit" >&2; exit 1; }
archive="$tmp_dir/vitte-$commit.tar.gz"
curl --fail --location --retry 3 "https://codeload.github.com/vitte-lang/vitte/tar.gz/$commit" -o "$archive"
version=$(tar -xOf "$archive" "vitte-$commit/VERSION" | tr -d '\r\n')
[ -n "$version" ] || { echo "Upstream archive did not contain a version" >&2; exit 1; }
port_version=$(printf '%s' "$version" | tr '_' '.')
printf '%s\n' "$port_version" | grep -Eq '^[0-9][0-9A-Za-z.]*$' || {
	echo "Cannot normalize upstream version for FreeBSD: $version" >&2
	exit 1
}
if command -v sha256sum >/dev/null 2>&1; then
	digest=$(sha256sum "$archive" | awk '{ print $1 }')
elif command -v shasum >/dev/null 2>&1; then
	digest=$(shasum -a 256 "$archive" | awk '{ print $1 }')
else
	digest=$(sha256 -q "$archive")
fi
size=$(wc -c < "$archive" | tr -d ' ')
distfile="vitte-lang-vitte-${port_version}-${commit}_GH0.tar.gz"
timestamp=$(date +%s)

python3 - "$repo_root" "$version" "$port_version" "$commit" "$digest" "$size" "$distfile" "$timestamp" <<'PY'
from pathlib import Path
import re
import sys

root, version, port_version, commit, digest, size, distfile, timestamp = sys.argv[1:]
makefile = Path(root) / "ports/lang/vitte/Makefile"
text = makefile.read_text()
replacements = {
    r"(?m)^DISTVERSION=\t.*$": f"DISTVERSION=\t{port_version}",
    r"(?m)^GH_TAGNAME=\t.*$": f"GH_TAGNAME=\t{commit}",
    r"(?m)^VITTE_VERSION=\t.*$": f"VITTE_VERSION=\t{version}",
}
for pattern, value in replacements.items():
    text, count = re.subn(pattern, value, text)
    if count != 1:
        raise SystemExit(f"Expected one Makefile match for {pattern}, found {count}")
makefile.write_text(text)

(Path(root) / "ports/lang/vitte/distinfo").write_text(
    f"TIMESTAMP = {timestamp}\n"
    f"SHA256 ({distfile}) = {digest}\n"
    f"SIZE ({distfile}) = {size}\n"
)
(Path(root) / "SOURCES/upstream.lock").write_text(
    f"vitte_version={version}\n"
    f"vitte_port_version={port_version}\n"
    f"vitte_commit={commit}\n"
    f"vitte_source_sha256={digest}\n"
    f"vitte_source_size={size}\n"
    "qbe_version=1.3\n"
    "qbe_port=devel/qbe\n"
)
PY

printf 'Updated Vitte to %s (%s, %s)\n' "$version" "$commit" "$digest"
