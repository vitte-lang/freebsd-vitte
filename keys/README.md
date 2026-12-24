# Repository signing keys

No signing key is published yet.

After an authorized maintainer provisions the repository key pair:

- Keep the private key only in the protected
  `FREEBSD_REPO_SIGNING_KEY` GitHub Actions secret.
- Publish the matching public key as
  `FREEBSD_REPO_PUBLIC_KEY` and verify its fingerprint independently.
- Never commit the private key or disable signature verification to work
  around a failed repository check.
