# Personal builds

The four topic branches start at upstream main. Make changes there and cherry-pick
their commits into `local/cosign` with `git cherry-pick -x <commit>`. Keep the
personal signing changes on this branch. Never use it as a PR base or head.

The initial picks are `fix/independent-image-builds`, `fix/distrobox-pin`,
`feat/fedora-45` and `fix/steambox`, in that order. The Fedora pick moves the
standalone Containerfile version into image-version.yaml and derives both tags
from it because the first pick introduced that file.

## Publish

Images publish under `ghcr.io/jedace07/toolboxes-local/<image>`. Fedora gets
both `45` and `latest`. Arch gets `latest` and a date tag.

Push the integration branch to the fork, then dispatch the workflows you need.

```bash
git push origin local/cosign
gh workflow run build-fedora-toolbox.yml --repo jedace07/toolboxes --ref local/cosign
gh workflow run build-arch-toolbox.yml --repo jedace07/toolboxes --ref local/cosign
```

The fork's `local-cosign` environment restricts `SIGNING_SECRET` and
`COSIGN_PASSWORD` to this branch. CI signs the pushed digest and verifies
it against this branch's public key. Base images retain their upstream keys.

## Verify a build

Use the full reference from the signing step's `Verified` line. For private
packages, use a GHCR login with package read access shared by Cosign and Podman.
The following commands use Cosign 2.6.1 as in CI. These signatures omit the
public transparency log.

```bash
git switch local/cosign
read -r -p 'Image including @sha256 digest: ' image
cosign verify --key cosign.pub --insecure-ignore-tlog=true "$image" &&
  podman pull "$image"
```
