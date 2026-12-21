# Signed toolbox demo

These are unofficial test builds from [jedace07/toolboxes](https://github.com/jedace07/toolboxes/tree/local/cosign).
The [combined patches](https://github.com/jedace07/toolboxes/tree/integration/full)
include independent image builds, Distrobox 1.8.2.5, Fedora 45 and SteamBox fixes.
The public key here belongs to this fork. Keep your existing Universal Blue trust settings.

## Try a box

Choose a name from the list below. All images use the prefix
`ghcr.io/jedace07/toolboxes-demo/` and the tag `latest`.

- `arch-toolbox`, `debian-toolbox`, `fedora-toolbox` (also tagged `45`), `ubuntu-toolbox`
- `wolfi-toolbox`, `wolfi-dx-toolbox`
- `steambox` (KDE), `steambox-gnome`
- `docker-distrobox`, `incus-distrobox` (require a rootful box with init, see the [app notes](README.md#incus-and-docker-distrobox))

This Bash example uses Skopeo, Cosign 3.1 or newer, Podman and Distrobox.
It resolves the tag once and uses that digest for verification and creation.
The demo uses key-based signatures without a public transparency log.
Check the key fingerprint with the publisher before trusting these builds.
Distrobox shares your home directory. Use a new name to keep existing boxes.

```bash
(
  set -euo pipefail
  name=arch-toolbox
  image="ghcr.io/jedace07/toolboxes-demo/$name"
  key=$(mktemp)
  trap 'rm -f "$key"' EXIT
  curl -fsSL https://raw.githubusercontent.com/jedace07/toolboxes/61e37b2edeed7b687960fc0f61720253f974ebab/cosign.pub -o "$key"
  echo "dcd4c6f63e12a81d032371382a1bb1df79e623ddd83143106bf7ca18199bd804  $key" | sha256sum -c -
  digest=$(skopeo inspect --format '{{.Digest}}' "docker://$image:latest")
  cosign verify --key "$key" --rekor-threshold=0 "$image@$digest"
  podman pull "$image@$digest"
  distrobox create --name "demo-$name" --image "$image@$digest"
)
```

For Cosign 2.6.1, replace `--rekor-threshold=0` with `--insecure-ignore-tlog=true`.
For a specific build, use the digest in the workflow's `Verified` line.

## What changed in SteamBox

The build drops the unavailable `lib32-openal` target, keeps `openal`, adds
`simde` and installs `protontricks` from the Arch repositories.
Each job checks the desktop portal packages and image label before publishing.

## Rebuild on the fork

Keep changes for upstream on the topic branches. Cherry-pick those commits into
`integration/full` and carry the combined changes into `local/cosign`.
The latter is the only branch allowed to use the signing environment.
Dispatch the matching workflow after pushing.

```bash
gh workflow run build-steambox.yml --repo jedace07/toolboxes --ref local/cosign
```
