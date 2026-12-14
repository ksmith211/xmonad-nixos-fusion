{
  description = "NixOS XMonad desktop for Apple Silicon VMware Fusion";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  inputs.firefox-nixpkgs.url = "github:NixOS/nixpkgs/a349d4b3ce421fa2a68b233bf13609665ebf0884";
  outputs = { self, nixpkgs, firefox-nixpkgs, ... }: {
    nixosConfigurations.fusion = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      specialArgs.firefoxPkgs = import firefox-nixpkgs { system = "aarch64-linux"; };
      modules = [ ./configuration.nix "${nixpkgs}/nixos/modules/virtualisation/vmware-image.nix" ];
    };
    packages.aarch64-linux.default = self.nixosConfigurations.fusion.config.system.build.vmwareImage;
    packages.aarch64-linux.vim-tools = import ./vim-tools.nix { pkgs = nixpkgs.legacyPackages.aarch64-linux; };
  };
}
