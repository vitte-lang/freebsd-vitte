# Contributing

## Port changes

Keep the port source-pinned, checksum-verified, and limited to the compiler,
CLI, runtime, and files required by the Vitte package manager. Do not add
unvalidated FreeBSD architectures or releases to the compatibility claims.

Before submitting changes:

1. Run `make check`.
2. Run the FreeBSD build and install-test workflows.
3. Keep `SOURCES/upstream.lock`, the port Makefile, and `distinfo` synchronized.
4. Do not include signing keys, tokens, or generated package artifacts.

Official FreeBSD Ports submission requires a monitored maintainer address,
license review for VFPL, and successful Poudriere builds for the proposed
release and architecture matrix.
