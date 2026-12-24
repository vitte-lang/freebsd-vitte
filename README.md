# Vitte for FreeBSD

This repository contains the `lang/vitte` FreeBSD port, native FreeBSD CI,
and the gated workflow for a signed `pkg` repository.

## Status

The port is pinned to the current upstream Vitte source snapshot and uses the
native FreeBSD `devel/qbe` port. FreeBSD 14.4/15.1 and amd64/aarch64 are
validation targets, not compatibility claims until the corresponding CI jobs
pass. RISC-V is excluded: upstream's FreeBSD host driver currently configures
amd64 and aarch64 only.

No signed package repository is published yet. Do not configure a client with
the example repository file until `FREEBSD_REPORT.md` records a public endpoint,
published public key, and successful package-install test. The requested custom
domain has not been configured; GitHub Pages is the planned fallback.

## FreeBSD Ports

`ports/lang/vitte` is an out-of-tree port candidate. It depends on the existing
FreeBSD `devel/qbe` port and the Python runtime; it does not bundle Linux
binaries or Vitte's separately distributed core, io, math, or json packages.

To try the port after cloning this repository, use a matching FreeBSD Ports
tree and copy the candidate into it. These commands are only valid once a
Ports tree and the port's source snapshot are reachable:

```sh
sudo pkg install -y git
sudo git clone --depth 1 https://git.FreeBSD.org/ports.git /usr/ports
sudo cp -R freebsd-vitte/ports/lang/vitte /usr/ports/lang/vitte
cd /usr/ports/lang/vitte
sudo make install clean
```

The `pkg install vitte` command is not available yet: it requires the first
signed public package repository publication. No public install instructions
are claimed as working before that publication.

## Validation and release

Run `make check` for local shell and metadata checks. Native FreeBSD compilation,
port tests, installation, smoke compilation, and removal are performed manually on FreeBSD
VMs. A package repository release requires both protected signing secrets and
successful build/install workflows. Publication signs `pkg` repository
metadata; clients must use the published public key and keep signature checks
enabled.

See [docs/compatibility.md](docs/compatibility.md),
[docs/ports-submission.md](docs/ports-submission.md), and
[FREEBSD_REPORT.md](FREEBSD_REPORT.md) for verified scope and blockers.
