# Compatibility

## Current evidence

The FreeBSD host driver in the pinned Vitte source maps `amd64` to QBE's
`amd64_sysv` target and `aarch64` to `arm64`. It does not configure FreeBSD
`riscv64`. This is source-level capability evidence, not a runtime test.

The CI matrix targets FreeBSD 14.4 and 15.1 on amd64 and aarch64. Consult
`FREEBSD_REPORT.md` for the actual job results; no target is supported until
its native build, install, compile/run, and removal checks pass.

GhostBSD and i386 are not declared compatible. Poudriere builds are not
validated yet.

## Dependencies

- FreeBSD base Clang and linker
- `devel/qbe`
- Python 3.10 or newer
- GNU Make for the upstream build system

The port uses FreeBSD's native QBE package rather than downloading a backend
during installation.

CI checks out the complete FreeBSD Ports tree at the quarterly branch revision
recorded in `SOURCES/ports.lock`. This keeps the framework and dependency
metadata (including the selected Python port's `Makefile.version`) available
and makes dependency resolution reproducible. The current snapshot selects
Python 3.12 and provides QBE 1.3.
