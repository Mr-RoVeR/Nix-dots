{ config, pkgs, ... }:
let
  emacsPackage = (pkgs.emacsPackagesFor pkgs.emacs-pgtk).emacsWithPackages (epkgs: [
    epkgs.treesit-grammars.with-all-grammars

    # Completion and navigation.
    epkgs.vertico
    epkgs.orderless
    epkgs.marginalia
    epkgs.consult
    epkgs.embark
    epkgs.corfu
    epkgs.cape
    epkgs.which-key

    # Coding, Git, and editing.
    epkgs.magit
    epkgs.diff-hl
    epkgs.yasnippet
    epkgs.yasnippet-snippets
    epkgs.rainbow-delimiters
    epkgs.nix-mode
    epkgs.web-mode
    epkgs.markdown-mode
    epkgs.yaml-mode
    epkgs.lua-mode
    epkgs.dockerfile-mode

    # Tsoding's Gruber Darker theme and optional Eglot JSON-RPC booster.
    epkgs.gruber-darker-theme
    epkgs.eglot-booster
  ]);
in
{
  services.emacs = {
    enable = true;
    defaultEditor = true;
    client.enable = true;
    socketActivation.enable = true;
    extraOptions = [
      "--init-directory=${config.xdg.configHome}/emacs"
    ];
  };

  programs.emacs = {
    enable = true;
    package = emacsPackage;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  fonts.fontconfig.enable = true;
  home.sessionPath = [ "${config.xdg.configHome}/emacs/bin" ];

  home.packages = with pkgs; [
    sqlite
    libxml2
    dockerfmt
    gopls
    editorconfig-core-c
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    inter
    emacs-lsp-booster

    (aspellWithDicts (d: [ d.en ]))
    pandoc
    graphviz
    gnuplot
    mpv
    gdb
    (texlive.withPackages (
      ps: with ps; [
        scheme-small
        dvisvgm
        latexmk
      ]
    ))

    # Language servers.
    nil
    basedpyright
    ruff
    typescript-language-server
    vscode-langservers-extracted
    svelte-language-server
    bash-language-server
    lua-language-server
    rust-analyzer
    clang-tools
    yaml-language-server
    texlab
    marksman

    # Formatters and linters.
    eslint_d
    prettier
    nixfmt
    stylua
    shfmt
    shellcheck
    rustfmt
  ];
}
