# /etc/nixos/configuration.nix
# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [
      # Include the results of the hardware scan.
      ./hardware-configuration.nix

      # Import your new, separate modules
      ./modules/config/steam.nix
      ./modules/config/nvidia.nix
    ];

  nixpkgs.config.permittedInsecurePackages = [
    "electron-41.10.7"
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use standard stable kernel (linuxPackages_latest kernel 7.2 has compilation issues with nvidia-open driver)
  boot.kernelPackages = pkgs.linuxPackages;

  # v4l2loopback for virtual webcam (used by OBS virtual camera)
  boot.extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback devices=1 video_nr=10 card_label="Virtual Cam" exclusive_caps=1
  '';

  # Enable unprivileged user namespaces (required for Electron app sandboxing)
  security.unprivilegedUsernsClone = true;

  # Define your hostname.
  networking.hostName = "nixos";

  # Enable networking
  networking.networkmanager.enable = true;

  # Map homeassistant.local directly to IPv4 address
  networking.extraHosts = ''
    192.168.0.24 homeassistant.local
  '';

  nix = {
    package = pkgs.nixVersions.stable;
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
  };

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system and KDE Plasma.
  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Unlock KWallet automatically at SDDM login via pam_kwallet.
  # Requires the wallet's password to match the user's login password.
  security.pam.services.sddm.kwallet.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  programs.noisetorch.enable = true;

  # Define a user account. Don't forget to set a password with 'passwd'.
  # No autoLogin: SDDM needs the real login/PAM flow to run so pam_kwallet
  # unlocks KWallet with your password. That's what was fixing
  # Discord/Antigravity getting logged out on every boot.
  users.users.km = {
    isNormalUser = true;
    description = "km";
    extraGroups = [ "networkmanager" "wheel" "dialout" "uucp" "input" "ydotool" ];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # Fonts
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  # Prefer Japanese glyph variants over Chinese for CJK characters
  fonts.fontconfig.localConf = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <alias>
        <family>sans-serif</family>
        <prefer>
          <family>Noto Sans CJK JP</family>
          <family>Noto Sans CJK KR</family>
          <family>Noto Sans CJK SC</family>
        </prefer>
      </alias>
      <alias>
        <family>serif</family>
        <prefer>
          <family>Noto Serif CJK JP</family>
          <family>Noto Serif CJK KR</family>
          <family>Noto Serif CJK SC</family>
        </prefer>
      </alias>
      <alias>
        <family>monospace</family>
        <prefer>
          <family>Noto Sans Mono CJK JP</family>
          <family>Noto Sans Mono CJK KR</family>
          <family>Noto Sans Mono CJK SC</family>
        </prefer>
      </alias>
    </fontconfig>
  '';

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    # wget
    git
    xclip
    headsetcontrol
    opencode
    opencode-desktop
    whisper-dictation
    # Wallpaper Engine content support for KDE Plasma (shows as a wallpaper type)
    kdePackages.wallpaper-engine-plugin
  ];

  # Auto-install LeetBuddy (Chrome extension) from the Web Store.
  environment.etc."opt/chrome/policies/managed/leetbuddy.json".text = ''
    {
      "ExtensionSettings": {
        "eoelobfmmfdopfgacemfebnhkchfaohg": {
          "installation_mode": "force_installed",
          "update_url": "https://clients2.google.com/service/update2/crx"
        }
      }
    }
  '';

  # ydotool daemon + socket so whisper-dictation can inject typed text
  # (Wayland-safe; xdotool/wtype cannot focus-inject under a compositor).
  programs.ydotool.enable = true;

  services.udev.packages = with pkgs; [ headsetcontrol ];

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 57621 ];
  networking.firewall.allowedUDPPorts = [ 5353 ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
