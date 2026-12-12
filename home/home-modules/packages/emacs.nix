{ pkgs, ... }:

{
  programs.emacs = {
    enable = true;

    # Native Wayland support for Hyprland
    package = pkgs.emacs-pgtk;

    extraPackages = epkgs: with epkgs; [
      evil
      evil-collection
      evil-surround
      evil-commentary
      evil-mc
      general
      which-key

      tokyo-night
      doom-modeline
      nerd-icons
      dashboard
      centaur-tabs
      indent-bars
      rainbow-mode
      hl-todo
      diff-hl

      # COMPLETION & FUZZY FINDING
      vertico
      orderless
      marginalia
      consult
      embark
      embark-consult

      # In-buffer completion
      corfu
      cape

      # SNIPPETS
      yasnippet
      yasnippet-snippets

      # FILE NAVIGATION & PROJECT MANAGEMENT
      treemacs
      treemacs-evil
      treemacs-nerd-icons
      harpoon
      perspective

      # CODE EDITING & FORMATTING
      apheleia
      treesit-auto
      treesit-grammars.with-all-grammars

      # GIT
      magit

      # TERMINAL
      vterm

      # ORG MODE
      org-modern

      # UNDO
      vundo
    ];
  };

  # SYSTEM DEVELOPMENT TOOLS

  home.packages = with pkgs; [

    # Core utilities
    git
    ripgrep
    fd
    tree
    file
    unzip
    zip

    # C / C++
    clang-tools
    cmake
    gnumake
    gdb

    # Python
    python3
    python3Packages.python-lsp-server
    black
    isort

    # Nix
    nil
    nixfmt

    # JavaScript / TypeScript / Web
    nodejs
    typescript
    typescript-language-server
    vscode-langservers-extracted
    prettier

    # Shell scripting
    bash-language-server
    shellcheck
    shfmt

    # Lua
    lua-language-server
    stylua

  ];
}