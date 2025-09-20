{ config, pkgs, ... }:
{
  home.username = "gnoll";  # Uncomment and adjust if needed
  home.homeDirectory = "/home/gnoll";  # Uncomment and adjust if needed
  home.stateVersion = "24.05";
  nixpkgs.config.allowUnfree = true;
  
  home.packages = with pkgs; [
    kitty
    foot

    ranger

    trash-cli
    atool
    neovim
    wl-clipboard
    
    bemoji

    ripgrep
    fzf
    fd
    bat
    eza
    duf
    procs
    navi
    tealdeer
    jq
    glow
    htop
    neofetch

    everforest-gtk-theme

    brave
    deluge

    godot

    obsidian

    libreoffice

    krita

    thunderbird
    
    lutris
    rpcs3
    pcsx2

    mpv
    vlc

    pavucontrol

    imv
    feh

    zathura
    foliate

    waybar
    wofi
    mako
    grim
    slurp
    hyprpaper
    sassc
    (flameshot.override { enableWlrSupport = true; })
    
    gcc
    nodejs
    python3
  ];
   


  gtk = {
    enable = true;
    
    theme = {
      name = "Everforest-Dark-BL"; # or "Everforest-Light-BL" for light variant
      package = pkgs.everforest-gtk-theme;
    };
    
    iconTheme = {
      name = "Papirus-Dark"; # Optional: compatible icon theme
      package = pkgs.papirus-icon-theme;
    };

    cursorTheme = {
      name = "Bibata-Modern-Classic"; # Optional: matching cursor
      package = pkgs.bibata-cursors;
      size = 24;
    };
  };

  # Set GTK theme for both GTK2 and GTK3/4
  home.sessionVariables = {
    GTK_THEME = "Everforest-Dark-BL";
  };

  # Optional: Configure Qt to match GTK theme
  qt = {
    enable = true;
    platformTheme = "gtk";
  };

   home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    SUDO_EDITOR = "nvim";
  };
  

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true; 
  };

  programs.fish = {
    enable = true;
    
    shellAliases = {
      ll = "eza -al";
      r = "ranger";
      rr = "ranger";
      cat = "bat";
      q = "exit";
    };
    
    functions = {
      set_editor = ''
        if test -n "$SSH_CONNECTION"
          set -gx EDITOR vim
        else
          set -gx EDITOR nvim
        end
      '';
      fish_greeting = ''
    set_color blue

    # Message
    set -l msg "Live and drink, aquafriend 🐟"

    # Get terminal width
    set -l cols (tput cols)

    # Get message length
    set -l len (string length -- $msg)

    # Compute padding (no parentheses!)
    set -l pad (math "$cols / 2 - $len / 2")

    # Print with spacing
    echo
    printf "%*s%s\n" $pad "" $msg
    echo

    set_color normal
      '';
    };
    
    # Fish shell init (runs on shell startup)
    shellInit = ''
      # Call the editor function
      set_editor
      
      # Fish-specific settings
      set -g fish_greeting  
      '';
    
    # Interactive shell init
    interactiveShellInit = ''
      # Any interactive-only setup can go here
    '';

   plugins = [
    {
      name = "tide";
      src = pkgs.fetchFromGitHub {
        owner = "IlanCosman";
        repo = "tide";
        rev = "v6.1.1";
        sha256 = "sha256-ZyEk/WoxdX5Fr2kXRERQS1U1QHH3oVSyBQvlwYnEYyc=";
      };
    }
  ];
 };
#home.sessionVariables.GTK_THEME = "Everforest-Dark-Medium-B-MB";
}
