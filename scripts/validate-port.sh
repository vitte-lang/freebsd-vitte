#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
makefile=$root/ports/lang/vitte/Makefile
distinfo=$root/ports/lang/vitte/distinfo
plist=$root/ports/lang/vitte/pkg-plist
lock=$root/SOURCES/upstream.lock

value() {
	sed -n "s/^$1=//p" "$lock"
}

version=$(value vitte_version)
port_version=$(value vitte_port_version)
commit=$(value vitte_commit)
digest=$(value vitte_source_sha256)
size=$(value vitte_source_size)
distfile="vitte-lang-vitte-${port_version}-${commit}_GH0.tar.gz"

normalized_version=$(printf '%s' "$version" | tr '_' '.')
[ "$normalized_version" = "$port_version" ] || { echo "Port version does not match normalized upstream version" >&2; exit 1; }
[ "${#commit}" -eq 40 ] || { echo "Upstream commit is not a full SHA" >&2; exit 1; }
[ "${#digest}" -eq 64 ] || { echo "Source checksum is not SHA-256" >&2; exit 1; }

grep -Fqx "DISTVERSION=	$port_version" "$makefile"
grep -Fqx "GH_TAGNAME=	$commit" "$makefile"
grep -Fqx "VITTE_VERSION=	$version" "$makefile"
grep -Fqx "BUILD_DEPENDS=	bash:shells/bash \\" "$makefile"
grep -Fqx "		python3:lang/python3 \\" "$makefile"
grep -Fqx '		qbe:devel/qbe' "$makefile"
grep -Fqx 'RUN_DEPENDS=	qbe:devel/qbe' "$makefile"
grep -Fqx 'ONLY_FOR_ARCHS=	aarch64 amd64' "$makefile"
grep -Fqx "VITTE_ARCH=	\${ARCH:S/amd64/x86_64/}" "$makefile"
grep -Fqx 'LICENSE_COMB=	dual' "$makefile"
grep -Fqx "LICENSE_FILE_VFPL=	\${WRKSRC}/LICENSE" "$makefile"
grep -Fqx "SHA256 ($distfile) = $digest" "$distinfo"
grep -Fqx "SIZE ($distfile) = $size" "$distinfo"
grep -Fqx '%%DOCSDIR%%/CLI_SYSTEM.md' "$plist"
grep -Fqx '%%DOCSDIR%%/PACKAGE_MANAGER.md' "$plist"
grep -q '^libexec/vitte/vitte_packages.py$' "$plist"
grep -q '^@dir lib/vitte/package$' "$plist"
if grep -Eq '(^|/)(package/(core|io|math|json)|vittesh|shoebill-editor|vfd-e|VitteLangVsCode)(/|$)' "$plist"; then
	echo "The port list contains an excluded Vitte component" >&2
	exit 1
fi
grep -Fq 'signature_type: "PUBKEY"' "$root/repositories/Vitte.conf.example"
if grep -Ei 'signature_type:[[:space:]]*"(none|off)"|trusted[[:space:]]*:[[:space:]]*yes|allow-unauthenticated|--nogpgcheck' "$root/repositories/Vitte.conf.example"; then
	echo "Repository config disables package signature verification" >&2
	exit 1
fi

if [ -n "${VITTE_SOURCE_ARCHIVE:-}" ]; then
	if command -v sha256sum >/dev/null 2>&1; then
		actual_digest=$(sha256sum "$VITTE_SOURCE_ARCHIVE" | awk '{ print $1 }')
	elif command -v shasum >/dev/null 2>&1; then
		actual_digest=$(shasum -a 256 "$VITTE_SOURCE_ARCHIVE" | awk '{ print $1 }')
	else
		actual_digest=$(sha256 -q "$VITTE_SOURCE_ARCHIVE")
	fi
	[ "$actual_digest" = "$digest" ] || { echo "Pinned source archive checksum mismatch" >&2; exit 1; }
fi

printf '%s\n' "Port metadata and safe-publication checks passed."
