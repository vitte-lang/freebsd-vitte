# FreeBSD distribution report

**Status:** the public packaging repository and candidate port exist; no
packages, signatures, or public repository metadata have been published.

## Repository

- Public repository: <https://github.com/vitte-lang/freebsd-vitte>
- Feature branch: `feat/initial-freebsd-ports`
- Draft pull request: <https://github.com/vitte-lang/freebsd-vitte/pull/1>
- FreeBSD 14.4/15.1 × amd64/aarch64 CI checks are queued; none has completed
  yet.
- `freebsd.vitte-lang.org` DNS and HTTPS are not configured or verified.
- GitHub Pages is the planned fallback, but no deployment has been made.

## Source and packaging

- Upstream: `vitte-lang/vitte`
- Source version: `1.0_12.2026_3`
- Pinned commit: `36a0470df426c839be6ea84b3c3306a521e30b48`
- Source archive SHA-256:
  `4c3e68a19a55c15f400be25b0e593d539bdf607df27746db7da9e54658b1c248`
- FreeBSD port version: `1.0.12.2026.3`; the original compiler version is
  preserved in the installed `VERSION` file.
- QBE: use the native FreeBSD `devel/qbe` port (version 1.3 at inspection);
  do not replace or bundle a Linux executable.
- The package candidate contains the compiler, CLI, runtime sources, package
  verification keys, documentation, and license materials. Separately
  distributed Vitte modules and editor products are excluded.

## Compatibility and tests

- No FreeBSD build or install test has been completed yet.
- CI is configured for FreeBSD 14.4 and 15.1, on amd64 and aarch64. These are
  test targets only until each matrix job passes.
- Upstream's native FreeBSD driver currently defines amd64 and aarch64; RISC-V
  is not advertised for FreeBSD.
- No GhostBSD, i386, Poudriere, package-upgrade, or public `pkg` installation
  has been validated.
- The candidate install instructions in `README.md` have not yet been run in a
  FreeBSD VM; do not treat them as verified installation commands.
- No compiler/runtime source correction has been made. CI is the next evidence
  point for any FreeBSD-specific changes.

## Publication blockers

- No public GitHub repository, pull request, or merge has been created yet.
- `freebsd.vitte-lang.org` DNS and HTTPS are not configured or verified.
- The GitHub Pages fallback is a plan only; it has not been deployed.
- No organization-controlled FreeBSD/Poudriere runner is configured. The
  signing workflow intentionally requires one so private keys are never sent
  to the third-party FreeBSD VM action used by CI tests.
- There is no authorized repository signing key in the local signing environment. The
  publication workflow fails closed unless protected signing secrets are set.
- The custom VFPL license needs FreeBSD Ports policy review before an official
  Ports submission. A monitored maintainer email must also be confirmed.
- No Poudriere jail or release build has been run.

## Official Ports status

The repository includes an out-of-tree `lang/vitte` port candidate. It has not
been submitted to or accepted by the FreeBSD Ports Collection. The native
`devel/qbe` port exists upstream and is used as the backend dependency.

## Installation commands

There are no verified `pkg install vitte` commands because no package
repository is public. Do not use the example repository configuration until
this report records the live endpoint, public key fingerprint, and successful
signature/install tests.
