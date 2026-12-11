;;; init.el -*- lexical-binding: t; -*-
(doom! :input

       :completion
       (corfu +icons +orderless)
       (vertico +icons)

       :ui
       deft
       doom
       doom-dashboard
       doom-quit
       (emoji +unicode)
       hl-todo
       indent-guides
       ligatures
       (modeline +light)
       nav-flash
       ophints
       (popup +defaults)
       smooth-scroll
       tabs
       treemacs
       unicode
       vc-gutter
       vi-tilde-fringe
       window-select
       workspaces
       zen

       :editor
       (evil +everywhere)
       file-templates
       fold
       (format +onsave)
       multiple-cursors
       rotate-text
       snippets
       word-wrap

       :emacs
       (dired +dirvish +icons)
       electric
       eww
       ibuffer
       tramp
       undo
       vc

       :term
       eshell
       vterm

       :checkers
       (syntax +flymake)
       (spell +flyspell +aspell)

       :tools
       direnv
       magit
       editorconfig
       (eval +overlay)
       (lookup +dictionary +docsets)
       (lsp +eglot)
       (magit +forge)
       make
       pdf
       rgb
       tmux
       tree-sitter
       upload

       :os
       tty

       :lang
       (cc +lsp +tree-sitter)
       data
       emacs-lisp
       (gdscript +lsp +tree-sitter)
       graphviz
       (javascript +lsp +tree-sitter)
       (json +lsp +tree-sitter)
       (latex +lsp +latexmk +cdlatex +fold)
       (lua +lsp +tree-sitter)
       markdown
       (nix +lsp +tree-sitter)
       (org +dragndrop +gnuplot +journal +pandoc +pomodoro +present +pretty +roam2)
       (python +lsp +tree-sitter)
       rest
       (rust +lsp +tree-sitter)
       (sh +fish +lsp +powershell +tree-sitter)
       (web +lsp +tree-sitter)
       (yaml +lsp +tree-sitter)
       ;;(java +lsp +tree-sitter)
       (go +lsp +tree-sitter)
       (docker + lsp +tree-sitter)
       
       :app
       calendar
       emms
       irc
       (rss +org)

       :config
       (default +bindings +smartparens))
