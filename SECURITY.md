# Security policy

Report security issues privately to the Vitte maintainers before public
disclosure. Do not include credentials, signing keys, or private repository
URLs in issues or pull requests.

## Package repository

- Client configuration must use the published HTTPS URL and the matching
  repository public key.
- Package and repository signature verification must remain enabled.
- Signing keys belong only in protected GitHub Actions secrets and must never
  be committed.
- Do not publish packages until native FreeBSD CI passes for the advertised
  ABI and the repository metadata signature has been verified from a clean VM.
- Source commits and archive checksums are pinned in `SOURCES/upstream.lock`.
