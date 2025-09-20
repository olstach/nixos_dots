# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:


{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  #home-manager.users.gnoll = import /home/gnoll/.config/home-manager/home.nix;
  home-manager.users.gnoll = import ./home/home.nix;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];


  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  #boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelPackages = pkgs.linuxPackages;
  #boot.kernelPackages = pkgs.linuxPackages_6_1; # or linuxPackages_5_15

  # boot with NVIDIA 
  boot.kernelParams = [ "nvidia_drm.modeset=1" ];
  
  boot.kernelModules = [ "snd-hda-intel" ];

  # hdmi proving
  boot.extraModprobeConfig = ''
    options snd_hda_intel enable=1,1 index=0,1 enable_msi=1
  '';

 #  boot.extraModprobeConfig = ''
 #    options snd-hda-intel enable_msi=1
 # '';

  #AppImage
  boot.binfmt.registrations.appimage = {
    wrapInterpreterInShell = false;
    interpreter = "${pkgs.appimage-run}/bin/appimage-run";
    recognitionType = "magic";
    offset = 0;
    mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
    magicOrExtension = ''\x7fELF....AI\x02'';
  };



  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Warsaw";
  
  location.latitude = 50.03;
  location.longitude = 19.56;
  location.provider = "manual";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pl_PL.UTF-8";
    LC_IDENTIFICATION = "pl_PL.UTF-8";
    LC_MEASUREMENT = "pl_PL.UTF-8";
    LC_MONETARY = "pl_PL.UTF-8";
    LC_NAME = "pl_PL.UTF-8";
    LC_NUMERIC = "pl_PL.UTF-8";
    LC_PAPER = "pl_PL.UTF-8";
    LC_TELEPHONE = "pl_PL.UTF-8";
    LC_TIME = "pl_PL.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  #services.xserver.displayManager.gdm = {
	#  enable = true;
	#  wayland = true; 
  #};
  #services.xserver.desktopManager.gnome.enable = true;
  
  services.xserver.displayManager.sddm.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
      ];
  };


  # Enable Hyprland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

 
 # Configure keymap in X11
  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "pl2";

  # Enable CUPS to print documents.
  services.printing.enable = true;


  #fixing nvidia sound
  environment.etc."alsa/conf.d/99-nvidia.conf".text = ''
  pcm.!default {
    type pulse
  }
  ctl.!default {
    type pulse
  }
'';

# Ensure PulseAudio is completely disabled and PipeWire handles everything
services.pulseaudio.enable = false;  # Already in your config - good!

# Enhanced PipeWire configuration with anti-crackling settings
services.pipewire = {
  enable = true;
  alsa.enable = true;
  alsa.support32Bit = true;
  pulse.enable = true;
  jack.enable = true;
  wireplumber.enable = true;
  
  # Anti-crackling configuration (moved from systemd override)
  extraConfig.pipewire."99-custom-sample-rate.conf" = {
    "context.properties" = {
      "default.clock.rate" = 48000;
      "default.clock.allowed-rates" = [ 44100 48000 96000 ]; 
      "default.clock.quantum" = 1024;
      "default.clock.min-quantum" = 32;  # From your override
      "default.clock.max-quantum" = 1024;
    };
  };
  
  # System-level scheduling optimizations (replaces your systemd override)
  extraConfig.pipewire."99-rt-prio.conf" = {
    "context.modules" = [
      {
        name = "libpipewire-module-rt";
        args = {
          "nice.level" = -15;
          "rt.prio" = 90;
        };
      }
    ];
  };
};


  # Bluetooth
   hardware.bluetooth = {
    enable = true;
    powerOnBoot = true; 
  };
  services.blueman.enable = true;


  security.pam.loginLimits = [
    { domain = "@audio"; item = "rtprio"; type = "soft"; value = "95"; }
    { domain = "@audio"; item = "rtprio"; type = "hard"; value = "99"; }
    { domain = "@audio"; item = "memlock"; type = "soft"; value = "unlimited"; }
    { domain = "@audio"; item = "memlock"; type = "hard"; value = "unlimited"; }
  ];


  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Enable NVIDIA drivers and OpenGL
  services.xserver.videoDrivers = [ "nvidia" ];
   
  hardware.graphics = {
     enable = true;
};

  hardware.nvidia = {
     modesetting.enable = true;
     powerManagement.enable = false;
     powerManagement.finegrained = false;
     open = true;
     nvidiaSettings = true;
     package = config.boot.kernelPackages.nvidiaPackages.stable;

};
 
  # NVIDIA-specific Wayland tweaks
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GL_GSYNC_ALLOWED = "0";
    __GL_VRR_ALLOWED = "0";
};
  
  programs.fish.enable = true;
  users.defaultUserShell = pkgs.fish;
  
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.gnoll = {
    isNormalUser = true;
    description = "gnoll";
    extraGroups = [ "networkmanager" "wheel" "audio" ];
    packages = with pkgs; [
        ];
  };

  # Nerdfonts
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.hack
    nerd-fonts.jetbrains-mono
    nerd-fonts.space-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-extra
    ];

  # Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };


  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    cmake
    gnumake
    git
    
    unzip
    bzip2
    unrar
    p7zip
    
    udiskie
    nicotine-plus

    home-manager

    kdePackages.dolphin
    kdePackages.qtsvg

    alsa-utils
    pciutils
    pavucontrol

    nvidia-vaapi-driver
    libva-utils
    
    gsettings-desktop-schemas 
    dconf
    
    libappindicator
    libappindicator-gtk3
    
    wlsunset
    networkmanagerapplet
    
    pkgs.tibetan-machine

    gamescope

   #wineWowPackages.staging
    (wineWowPackages.stable.override { waylandSupport = true; })
    pkgs.winetricks
  ];


 # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = { 
    enable = true;
    ports = [ 2222 ];
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 2222 ];
  # networking.firewall.allowedUDPPorts = [ ... ];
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
