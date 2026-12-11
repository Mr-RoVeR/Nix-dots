{ config, pkgs, ... }:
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
    package = (pkgs.emacsPackagesFor pkgs.emacs-pgtk).emacsWithPackages (epkgs: [
      epkgs.treesit-grammars.with-all-grammars
      epkgs.pdf-tools
    ]);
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
    (texlive.withPackages (
      ps: with ps; [
        scheme-small
        dvisvgm
        latexmk
      ]
    ))

    # Language servers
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

    # Linters / formatters
    eslint_d
    prettier
    nixfmt
    stylua
    shfmt
    shellcheck
    rustfmt
  ];
}
