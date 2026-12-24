# Poudriere builds

The port is intended to be built in a clean Poudriere jail for every published
FreeBSD ABI. Poudriere has not yet been provisioned or run for this project.

On a FreeBSD build host, configure a jail matching the target release and a
ports tree containing this repository's `ports/lang/vitte` overlay. Then set:

- `POUDRIERE_JAIL` to that configured jail name.
- `POUDRIERE_PORTS_TREE` to the configured ports tree name.
- The configured Poudriere ports tree must contain this repository's
  `ports/lang/vitte` overlay. `POUDRIERE_PORTS_DIR` may override its default
  path at `/usr/local/poudriere/ports/${POUDRIERE_PORTS_TREE}`.

Run `scripts/poudriere-build.sh`. It invokes `poudriere bulk` for
`lang/vitte`; the QBE dependency is resolved from the native `devel/qbe` port.
The output repository is
`/usr/local/poudriere/data/packages/${POUDRIERE_JAIL}-${POUDRIERE_PORTS_TREE}`.

Only a completed Poudriere build plus the matching native install test is
eligible for a signed repository release.
