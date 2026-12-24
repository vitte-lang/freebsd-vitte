# FreeBSD Ports submission

`ports/lang/vitte` is an out-of-tree candidate, not an accepted FreeBSD port.
The FreeBSD Ports tree already provides QBE as `devel/qbe`; this candidate
depends on that native port.

Before submitting an upstream Ports change:

1. Confirm a monitored maintainer email address.
2. Obtain FreeBSD license-policy review for the custom VFPL terms.
3. Run `portlint` and `portclippy` on a matching Ports tree.
4. Build and test with Poudriere for each proposed FreeBSD release and
   architecture.
5. Submit the port through the FreeBSD Ports contribution process and wait
   for maintainer review and acceptance.

Do not document `pkg install vitte` as an official FreeBSD package until the
port is accepted into the official Ports tree and packages are published by
the FreeBSD package builders.
