{ config, pkgs, firefoxPkgs, lib, ... }:
let
  original = ./config;
  vimTools = import ./vim-tools.nix { inherit pkgs; };
  scripts = [ "volume_down.sh" "volume_up.sh" "searchyoutube" "watchyoutube" "msearch" "myoutube" "urlhandler" "vimbopen" "notidict" "notitrans" "gnome-lynx.sh" "get-volume.sh" "get-brightness.sh" "bitcoin_bpi.sh" "convert_avi_mkv.sh" "convert_flv_mkv.sh" "netcatmymovie.sh" "playiso.sh" "plaympvoverx.sh" "cpm" "mplay" "pom" "moonphase" "brightnessup" "brightnessdown" "xmobar2" "imgur-screenshot" "stalone.sh" "vmware-auto-resize" ];
  repoScripts = pkgs.runCommand "xmonad-user-scripts" { nativeBuildInputs = [ pkgs.perl ]; } (''
    mkdir -p $out/bin
  '' + lib.concatMapStringsSep "\n" (f: ''
    cp ${original}/${f} $out/bin/${f}
    chmod +x $out/bin/${f}
    if ! head -c 2 $out/bin/${f} | grep -q '#!'; then sed -i '1i#!/usr/bin/env bash' $out/bin/${f}; fi
  '') scripts + ''
    substituteInPlace $out/bin/gnome-lynx.sh --replace-fail /usr/bin/gnome-terminal gnome-terminal
    substituteInPlace $out/bin/msearch --replace-fail youtube-dl yt-dlp
    substituteInPlace $out/bin/volume_down.sh --replace-fail 'amixer -q set Master 5%- unmute;' 'pactl set-sink-volume @DEFAULT_SINK@ -5%; pactl set-sink-mute @DEFAULT_SINK@ 0;'
    substituteInPlace $out/bin/volume_up.sh --replace-fail 'amixer -q set Master 5%+ unmute;' 'pactl set-sink-volume @DEFAULT_SINK@ +5%; pactl set-sink-mute @DEFAULT_SINK@ 0;'
    patchShebangs $out/bin
  '');
  xmonadConfig = pkgs.runCommand "xmonad-config" {} ''
    cp ${original}/xmonad.hs xmonad.hs
    chmod +w xmonad.hs
    substituteInPlace xmonad.hs --replace-fail /usr/local/bin/ "" --replace-fail /usr/bin/terminator terminator --replace-fail /usr/bin/i3lock i3lock --replace-fail 'focusFollowsMouse = False' 'startupHook = spawn "$HOME/.local/bin/vmware-auto-resize", focusFollowsMouse = False'
    cp xmonad.hs $out
  '';
in {
  nixpkgs.config.allowUnfree = true;
  networking.hostName = "xmonad-fusion";
  networking.networkmanager.enable = true;
  time.timeZone = "UTC";
  services.xserver.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.windowManager.xmonad.enable = true;
  services.xserver.windowManager.xmonad.enableContribAndExtras = true;
  services.xserver.windowManager.xmonad.enableConfiguredRecompile = true;
  services.displayManager.defaultSession = "none+xmonad";
  services.displayManager.autoLogin = { enable = true; user = "desktop"; };
  services.xserver.windowManager.xmonad.config = xmonadConfig;
  services.xserver.displayManager.sessionCommands = ''
    mkdir -p "$HOME/.sysinfo" "$HOME/.chat" "$HOME/.screenlayout" "$HOME/.xmonad" "$HOME/.local/bin" "$HOME/.config/terminator" "$HOME/.config/dunst" "$HOME/.config/mpv/scripts" "$HOME/.config/mpv/script-opts" "$HOME/.config/zathura" "$HOME/.lynx"
    test -f "$HOME/.screenlayout/mars-curiosity.png" || ${pkgs.imagemagick}/bin/magick ${original}/screenlayout/mars-curiosity.jpg "$HOME/.screenlayout/mars-curiosity.png"
    cp -n ${original}/screenlayout/mars-curiosity.jpg "$HOME/.screenlayout/" || true
    cp -n ${original}/screenlayout/setup.sh "$HOME/.screenlayout/setup.sh" || true
    chmod u+x "$HOME/.screenlayout/setup.sh" || true
    for bar in xmobarrc xmobarrc2; do
      if [ ! -e "$HOME/.$bar" ]; then
        sed -e 's/Network "enp3s0"/DynNetwork/' -e 's/%enp3s0%/%dynnetwork%/g' "${original}/$bar" > "$HOME/.$bar"
      fi
    done
    cp -n ${xmonadConfig} "$HOME/.xmonad/xmonad.hs" || true
    cp -n ${repoScripts}/bin/vmware-auto-resize "$HOME/.local/bin/vmware-auto-resize" || true
    chmod u+x "$HOME/.local/bin/vmware-auto-resize" || true
    cp -n ${original}/dunstrc "$HOME/.config/dunst/dunstrc" || true
    cp -n ${original}/zathurarc "$HOME/.config/zathura/zathurarc" || true
    test -e "$HOME/.mailcap" || sed 's/; sxiv /; nsxiv /' ${original}/mailcap > "$HOME/.mailcap"
    cp -n ${original}/lynx/lynx.cfg ${original}/lynx/lynx.lss "$HOME/.lynx/" || true
    cp -n ${original}/config/stalonetrayrc "$HOME/.stalonetrayrc" || true
    cp -n ${original}/terminator-config "$HOME/.config/terminator/config" || true
    cp -n ${original}/mpv-youtube-quality/youtube-quality.lua "$HOME/.config/mpv/scripts/" || true
    cp -n ${original}/mpv-youtube-quality/youtube-quality.conf "$HOME/.config/mpv/script-opts/" || true
    chmod u+w "$HOME/.xmonad/xmonad.hs" "$HOME/.xmobarrc" "$HOME/.xmobarrc2" "$HOME/.mailcap" "$HOME/.stalonetrayrc" "$HOME/.config/terminator/config" "$HOME/.config/dunst/dunstrc" "$HOME/.config/zathura/zathurarc" "$HOME/.config/mpv/scripts/youtube-quality.lua" "$HOME/.config/mpv/script-opts/youtube-quality.conf" || true
    touch "$HOME/.sysinfo/volume" "$HOME/.sysinfo/volume2" "$HOME/.sysinfo/brightness" "$HOME/.sysinfo/bitcoin" "$HOME/.chat/chat"
    ${pkgs.feh}/bin/feh --bg-fill "$HOME/.screenlayout/mars-curiosity.jpg" &
    ${pkgs.stalonetray}/bin/stalonetray &
    ${pkgs.dunst}/bin/dunst &
    ${pkgs.networkmanagerapplet}/bin/nm-applet &
    ${repoScripts}/bin/get-volume.sh &
    ${repoScripts}/bin/get-brightness.sh &
    ${repoScripts}/bin/bitcoin_bpi.sh &
  '';
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = { enable = true; pulse.enable = true; alsa.enable = true; };
  users.users.desktop = { isNormalUser = true; extraGroups = [ "wheel" "networkmanager" ]; initialPassword = "nixos"; };
  environment.systemPackages = (with pkgs; [ repoScripts terminator gnome-terminal xterm xmobar dmenu i3lock xsel xclip xorg.xrandr xorg.xprop dunst libnotify mpv mplayer yt-dlp ffmpeg lynx vimb feh nsxiv scrot xdg-utils zathura curl wget jq pulsemixer pulseaudio alsa-utils libcanberra-gtk3 networkmanagerapplet stalonetray brightnessctl perl socat netcat-openbsd imagemagick git ]) ++ [ firefoxPkgs.firefox vimTools ];
  programs.bash.completion.enable = true;
  system.stateVersion = "25.11";
}
