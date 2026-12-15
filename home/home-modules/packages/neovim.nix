{ pkgs, ... }:

let
  treesitterParsers = pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [
    # Core
    p.lua
    p.vim
    p.vimdoc
    p.query

    # Configuration
    p.nix
    p.bash
    p.json
    p.yaml
    p.toml

    # Web
    p.html
    p.css
    p.javascript
    p.typescript
    p.tsx
    p.svelte

    # Programming
    p.python
    p.c
    p.cpp
    p.rust
    p.go
    p.svelte
    p.markdown
    p.markdown_inline
  ]);

in
{
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    defaultEditor = true;

    extraPackages = with pkgs; [
      # ==========================================
      # Language servers
      # ==========================================

      lua-language-server
      nixd
      bash-language-server
      vscode-langservers-extracted

      basedpyright
      ruff

      typescript-language-server
      svelte-language-server

      rust-analyzer
      gopls
      clang-tools

      # ==========================================
      # Language runtimes and compilers
      # ==========================================

      python3
      nodejs
      go

      gcc
      rustc
      cargo
      gnumake

      # ==========================================
      # Linters and formatters
      # ==========================================

      eslint_d
      pylint
      clippy

      stylua
      nixfmt
      black
      isort
      prettier
      rustfmt

      # ==========================================
      # Debuggers
      # ==========================================

      python3Packages.debugpy
      delve
      vscode-extensions.vadimcn.vscode-lldb.adapter

      # ==========================================
      # Utilities
      # ==========================================

      ripgrep
      fd
      tree-sitter
      git
      curl
      unzip
      lazygit
    ];
  };

  xdg.dataFile."nvim/site/pack/nix/start/nvim-treesitter".source = treesitterParsers;
}
