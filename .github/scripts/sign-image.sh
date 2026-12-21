#!/usr/bin/env bash
set -euo pipefail

: "${IMAGE_REGISTRY:?}" "${IMAGE_NAME:?}" "${IMAGE_DIGEST:?}"
: "${COSIGN_PRIVATE_KEY:?}" "${COSIGN_PASSWORD:?}"
[[ "$IMAGE_DIGEST" =~ ^sha256:[0-9a-f]{64}$ ]]

image="${IMAGE_REGISTRY,,}/$IMAGE_NAME@$IMAGE_DIGEST"
cosign sign --yes --tlog-upload=false --key env://COSIGN_PRIVATE_KEY "$image"
cosign verify --key cosign.pub --insecure-ignore-tlog=true "$image" > /dev/null
printf 'Verified %s\n' "$image"
