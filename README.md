# NixOS with XMonad for VMware Fusion

An ARM64 NixOS 25.11 configuration based on [ksmith211/xmonad-config](https://github.com/ksmith211/xmonad-config), revision `a20610629e89fee3fa1f8d6be1dcc473c5f48271`. The machine is configured for Fusion on Apple Silicon, with XMonad, xmobar, VMware guest tools, NetworkManager, PipeWire, and the applications and scripts referenced by the desktop configuration.

The initial desktop account is `desktop`, with password `nixos` and graphical automatic login enabled. Run `passwd` after the first boot to change the password. The VM is intended for a trusted local environment; change the login policy in `configuration.nix` for other use.

The original XMonad key bindings use Alt as the modifier. Alt+N opens Terminator, Alt+B opens Firefox, Alt+Shift+Enter opens an xterm, and Alt+Q recompiles and restarts XMonad. The source copied to `~/.xmonad/xmonad.hs` and the other home configuration files are editable. Changes made inside the VM are local to that VM; update this repository separately to preserve them in a rebuilt image.

The guest adapts the repository's hard-coded program paths, volume controls, brightness controls, and network device to the VM. Internet-based services and scripts depend on their upstream providers; Imgur uploads need appropriate credentials. The multi-monitor layout and Mattermost/Slack bridge configuration may require site-specific settings.

Terminator defaults to Monaco 14. Monaco is not redistributed in this repository; install your own licensed copy under `~/.local/share/fonts` on a newly built guest. An XMonad startup helper follows VMware's preferred display mode when the Fusion window changes size. In Fusion, enable **View → Autosize → Autofit Guest** if resizing is disabled.

Firefox is pinned separately to version 162 so it can open profiles created by more recent host versions. Host SSH keys and Firefox profiles are personal data and are deliberately not included in this repository or in newly built images. Copy them into an individual guest only when needed; a VM containing private keys should be protected with a strong guest password and suitable host storage encryption.

The system includes Python 3-enabled Vim, Jedi, isort, autopep8, Ruff, Node.js, ESLint, Go, gopls, goimports, fzf and build tools. A personal `~/.vim`, `.vimrc` and plugin tree are not included in this repository. If importing a Vim setup that uses Tern or vim-jsdoc, install their Node dependencies in the corresponding plugin directories; their upstream versions may be old. The legacy `gocode` helper can be built from its copied source with `GO111MODULE=off CGO_ENABLED=0 go build -o ~/.local/bin/gocode .` from `~/.vim/plugged/gocode`.

## Build

Run `./build-image.sh` from a Mac with Docker Desktop running, or build `.#` using Nix on an ARM64 Linux host. The build downloads several gigabytes, requires substantial additional temporary disk space, and writes the resulting image to `image/`. Run `./create-fusion-vm.sh` to create a Fusion bundle with a 24 GB virtual disk; the guest expands its root filesystem on boot. The Docker build persists its Nix store in the `xmonad-nixos-store` volume. It enables Nix's `kvm` scheduling feature because the image builder uses QEMU and can fall back to software emulation when KVM is unavailable in Docker Desktop. Image creation can be slow.

The image was built and booted with VMware Fusion on Apple Silicon. The boot logs show automatic login, XMonad recompilation, xmobar startup and VMware Tools; the guest received a network address and its volume monitor produced a value. Shell scripts passed syntax checks. Interactive testing of every shortcut, audio output, external service and multi-monitor configuration remains outstanding; the boot log also recorded an audio-device reset timeout.
