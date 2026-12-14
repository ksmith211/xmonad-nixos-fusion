#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -e image ]]; then
  echo 'Move or remove the existing image directory before rebuilding.' >&2
  exit 1
fi
docker run --rm --privileged \
  -v xmonad-nixos-store:/nix \
  -v "$PWD:/work" -w /work nixos/nix:2.28.3 \
  sh -c 'nix --extra-experimental-features "nix-command flakes" --extra-system-features kvm build .# --no-link --print-out-paths -L > /tmp/image-path && mkdir /work/image && for file in "$(cat /tmp/image-path)"/*.vmdk; do cat "$file" > "/work/image/$(basename "$file")"; done'
