{ pkgs }:
let
  python = pkgs.python3.withPackages (p: with p; [ jedi isort autopep8 pip setuptools wheel ]);
  vim = pkgs.writeShellScriptBin "vim" ''
    export PYTHONPATH="${python}/${pkgs.python3.sitePackages}''${PYTHONPATH:+:$PYTHONPATH}"
    exec ${pkgs.vim-full}/bin/vim "$@"
  '';
in pkgs.buildEnv {
  name = "xmonad-vim-tools";
  paths = [
    vim python pkgs.nodejs pkgs.eslint pkgs.ruff
    pkgs.go pkgs.gotools pkgs.gopls pkgs.fzf
    pkgs.gcc pkgs.gnumake
  ];
  pathsToLink = [ "/bin" ];
  ignoreCollisions = true;
}
