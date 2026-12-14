#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bundle="$PWD/XMonad NixOS ARM.vmwarevm"
disk_manager='/Applications/VMware Fusion.app/Contents/Library/vmware-vdiskmanager'
shopt -s nullglob
images=(image/*.vmdk)
if (( ${#images[@]} != 1 )); then
  echo 'Expected exactly one VMDK in image/. Run ./build-image.sh first.' >&2
  exit 1
fi
if [[ -e "$bundle" ]]; then
  echo "VM bundle already exists: $bundle" >&2
  exit 1
fi
[[ -x "$disk_manager" ]] || { echo 'VMware Fusion is not installed in /Applications.' >&2; exit 1; }
mkdir "$bundle"
cp fusion.vmx "$bundle/XMonad NixOS ARM.vmx"
mv "${images[0]}" "$bundle/nixos.vmdk"
"$disk_manager" -x 24GB "$bundle/nixos.vmdk"
echo "Created $bundle"
