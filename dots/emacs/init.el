;;; init.el --- RoVeR's native Emacs configuration -*- lexical-binding: t; -*-

;; This is ordinary Emacs, not a framework.  Nix supplies every third-party
;; package, while this file controls behaviour and keybindings.

(require 'use-package)
(require 'cl-lib)

;; Keep mutable state out of the read-only dotfiles tree.  The init directory
;; is a symlink into the Nix configuration repository.
(defvar rover/state-directory
  (expand-file-name "emacs/"
                    (or (getenv "XDG_STATE_HOME")
                        (expand-file-name ".local/state/" "~"))))
(make-directory rover/state-directory t)

(setq custom-file (expand-file-name "custom.el" rover/state-directory)
      savehist-file (expand-file-name "history" rover/state-directory)
      recentf-save-file (expand-file-name "recentf" rover/state-directory)
      save-place-file (expand-file-name "places" rover/state-directory)
      bookmark-default-file (expand-file-name "bookmarks" rover/state-directory)
      project-list-file (expand-file-name "projects" rover/state-directory)
      auto-save-list-file-prefix (expand-file-name "auto-save-list/.saves-" rover/state-directory)
      url-cache-directory (expand-file-name "url-cache/" rover/state-directory)
      tramp-persistency-file-name (expand-file-name "tramp" rover/state-directory)
      use-package-always-ensure nil
      use-package-expand-minimally t
      gc-cons-threshold (* 64 1024 1024)
      gc-cons-percentage 0.1
      read-process-output-max (* 1024 1024)
      process-adaptive-read-buffering nil
      large-file-warning-threshold (* 100 1024 1024)
      ring-bell-function #'ignore
      use-short-answers t
      confirm-kill-processes nil
      make-backup-files t
      backup-directory-alist `(("." . ,(expand-file-name "backups/" rover/state-directory)))
      auto-save-file-name-transforms `((".*" ,(expand-file-name "auto-save/" rover/state-directory) t))
      create-lockfiles nil
      sentence-end-double-space nil
      require-final-newline t
      tab-width 4
      indent-tabs-mode nil
      fill-column 88
      scroll-margin 6
      scroll-conservatively 101
      mouse-wheel-scroll-amount '(1 ((shift) . 5))
      mouse-wheel-progressive-speed nil
      default-frame-alist (append default-frame-alist '((width . 120) (height . 38))))

(make-directory (expand-file-name "backups/" rover/state-directory) t)
(make-directory (expand-file-name "auto-save/" rover/state-directory) t)
(make-directory (expand-file-name "auto-save-list/" rover/state-directory) t)
(make-directory (expand-file-name "url-cache/" rover/state-directory) t)
(make-directory (expand-file-name "eln-cache/" rover/state-directory) t)
(when (boundp 'native-comp-eln-load-path)
  ;; Do not let native compilation write into the symlinked dotfiles repo.
  (let ((config-cache (expand-file-name "eln-cache/" user-emacs-directory)))
    (setq native-comp-eln-load-path
          (cons (expand-file-name "eln-cache/" rover/state-directory)
                (cl-remove-if
                 (lambda (directory)
                   (equal (directory-file-name (expand-file-name directory))
                          (directory-file-name config-cache)))
                 native-comp-eln-load-path)))))
(when (file-exists-p custom-file)
  (load custom-file t t))

;; ---------------------------------------------------------------------------
;; The frame: quiet, warm, and deliberately uncluttered.
;; ---------------------------------------------------------------------------

(setq inhibit-startup-screen t
      initial-scratch-message nil
      initial-major-mode 'fundamental-mode
      frame-title-format '("%b  ·  Emacs"))

(defun rover/configure-frame (frame)
  "Apply the GUI font and cursor to FRAME, including daemon-created frames."
  (when (display-graphic-p frame)
    (with-selected-frame frame
      (set-face-attribute 'default frame
                          :family "JetBrainsMono Nerd Font"
                          :height 145
                          :weight 'regular)
      (set-face-attribute 'cursor frame :background "#ffdd33"))))

(add-hook 'after-make-frame-functions #'rover/configure-frame)
(rover/configure-frame (selected-frame))

(setq-default cursor-type 'box
              display-line-numbers-type 'relative
              truncate-lines nil)

(global-display-line-numbers-mode 1)
(global-hl-line-mode 1)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)
(global-auto-revert-mode 1)
(global-so-long-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(recentf-mode 1)
(winner-mode 1)
(repeat-mode 1)
(delete-selection-mode 1)
(electric-pair-mode 1)
(show-paren-mode 1)
(column-number-mode 1)
(size-indication-mode 1)

(dolist (hook '(term-mode-hook
                shell-mode-hook
                eshell-mode-hook
                dired-mode-hook
                minibuffer-setup-hook))
  (add-hook hook (lambda () (display-line-numbers-mode -1))))

(when (fboundp 'pixel-scroll-precision-mode)
  (pixel-scroll-precision-mode 1))

;; Use Tsoding's familiar Gruber Darker palette.  Modus is a reliable built-in
;; fallback if the theme package is not on the load-path for some reason.
(condition-case err
    (load-theme 'gruber-darker t)
  (error
   (message "Gruber Darker unavailable (%s); using Modus Vivendi" err)
   (load-theme 'modus-vivendi t)))

(with-eval-after-load 'font-lock
  (set-face-attribute 'font-lock-comment-face nil :slant 'italic))

;; ---------------------------------------------------------------------------
;; Editing fundamentals.
;; ---------------------------------------------------------------------------

(setq-default show-trailing-whitespace nil)
(add-hook 'before-save-hook
          (lambda ()
            (when (derived-mode-p 'prog-mode)
              (delete-trailing-whitespace))))

(defun rover/toggle-transparency ()
  "Toggle the current frame between transparent and opaque."
  (interactive)
  (let* ((current (or (frame-parameter nil 'alpha-background) 100))
         (next (if (< (if (numberp current) current 100) 100) 100 95)))
    (set-frame-parameter nil 'alpha-background next)
    (message "Frame opacity: %s%%" next)))

(defun rover/open-config ()
  "Open this Emacs configuration."
  (interactive)
  (find-file (expand-file-name "init.el" user-emacs-directory)))

(global-set-key (kbd "<f6>") #'recompile)
(global-set-key (kbd "<f5>") #'compile)
(global-set-key (kbd "C-x C-b") #'ibuffer)
(global-set-key (kbd "C-c c") #'compile)
(global-set-key (kbd "C-c r") #'recompile)
(global-set-key (kbd "C-c d") #'gdb)
(global-set-key (kbd "C-c e") #'eshell)
(global-set-key (kbd "C-c s") #'shell)
(global-set-key (kbd "C-c o") #'rover/open-config)
(global-set-key (kbd "C-c T") #'rover/toggle-transparency)
(global-set-key (kbd "M-n") #'next-error)
(global-set-key (kbd "M-p") #'previous-error)
(global-set-key (kbd "M-<left>") #'windmove-left)
(global-set-key (kbd "M-<right>") #'windmove-right)
(global-set-key (kbd "M-<up>") #'windmove-up)
(global-set-key (kbd "M-<down>") #'windmove-down)
(windmove-default-keybindings)

(setq compilation-scroll-output 'first-error
      compilation-always-kill t
      compilation-ask-about-save nil
      gdb-many-windows t
      gdb-show-main t)

;; ---------------------------------------------------------------------------
;; Built-in project, file, and shell tools.
;; ---------------------------------------------------------------------------

(require 'project)
(keymap-set global-map "C-c p" project-prefix-map)
(global-set-key (kbd "C-c t") #'project-find-file)

(use-package dired
  :ensure nil
  :commands (dired dired-jump)
  :bind (("C-x C-j" . dired-jump))
  :custom
  (dired-listing-switches "-alh --group-directories-first")
  (dired-dwim-target t)
  (dired-kill-when-opening-new-dired-buffer t))

(use-package shell
  :ensure nil
  :commands shell
  :custom (comint-prompt-read-only t))

(use-package eshell
  :ensure nil
  :commands eshell)

(use-package which-key
  :ensure nil
  :hook (after-init . which-key-mode)
  :custom (which-key-idle-delay 0.45))

;; ---------------------------------------------------------------------------
;; Completion.  Vertico is for the minibuffer; Corfu is for code buffers.
;; ---------------------------------------------------------------------------

(use-package vertico
  :ensure nil
  :hook (after-init . vertico-mode)
  :custom (vertico-cycle t))

(use-package orderless
  :ensure nil
  :demand t
  :init
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :ensure nil
  :hook (after-init . marginalia-mode))

(use-package consult
  :ensure nil
  :bind (("C-x b" . consult-buffer)
         ("M-s l" . consult-line)
         ("M-s r" . consult-ripgrep)
         ("M-g i" . consult-imenu)
         ("M-y" . consult-yank-pop)))

(use-package embark
  :ensure nil
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)
         ("C-h B" . embark-bindings)))

(use-package corfu
  :ensure nil
  :hook (after-init . global-corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  (corfu-preselect 'prompt)
  (corfu-quit-no-match 'separator)
  (corfu-preview-current nil)
  (tab-always-indent 'complete)
  :config
  (require 'corfu-popupinfo nil t)
  (when (fboundp 'corfu-popupinfo-mode)
    (corfu-popupinfo-mode 1)))

(use-package cape
  :ensure nil
  :demand t
  :init
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev))

;; ---------------------------------------------------------------------------
;; Coding: Tree-sitter, Eglot, Flymake, and real command-line toolchains.
;; ---------------------------------------------------------------------------

(setq treesit-font-lock-level 4
      eglot-autoshutdown t
      eglot-sync-connect 1
      eglot-send-changes-idle-time 0.5
      flymake-no-changes-timeout 0.5)

;; Prefer native Tree-sitter major modes only when the matching grammar exists.
(when (and (fboundp 'treesit-available-p) (treesit-available-p))
  (dolist (entry '((c-mode c-ts-mode c)
                   (c++-mode c++-ts-mode cpp)
                   (python-mode python-ts-mode python)
                   (js-mode js-ts-mode javascript)
                   (json-mode json-ts-mode json)
                   (css-mode css-ts-mode css)
                   (sh-mode bash-ts-mode bash)
                   (rust-mode rust-ts-mode rust)
                   (go-mode go-ts-mode go)))
    (when (and (fboundp (cadr entry))
               (treesit-language-available-p (caddr entry)))
      (add-to-list 'major-mode-remap-alist (cons (car entry) (cadr entry))))))

(use-package eglot
  :ensure nil
  :hook ((c-mode . eglot-ensure)
         (c++-mode . eglot-ensure)
         (c-ts-mode . eglot-ensure)
         (c++-ts-mode . eglot-ensure)
         (python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (rust-ts-mode . eglot-ensure)
         (go-ts-mode . eglot-ensure)
         (js-ts-mode . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
         (tsx-ts-mode . eglot-ensure)
         (json-ts-mode . eglot-ensure)
         (css-ts-mode . eglot-ensure)
         (html-mode . eglot-ensure)
         (sh-mode . eglot-ensure)
         (bash-ts-mode . eglot-ensure)
         (nix-mode . eglot-ensure)
         (web-mode . eglot-ensure)
         (yaml-mode . eglot-ensure)
         (markdown-mode . eglot-ensure)
         (lua-mode . eglot-ensure)
         (tex-mode . eglot-ensure))
  :bind (:map eglot-mode-map
              ("C-c f" . rover/format-buffer)
              ("C-c a" . eglot-code-actions)
              ("C-c h" . eldoc-doc-buffer))
  :config
  (add-to-list 'eglot-server-programs
               '((c-mode c++-mode c-ts-mode c++-ts-mode)
                 . ("clangd" "--background-index" "--clang-tidy")))
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("basedpyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((nix-mode) . ("nil")))
  (add-to-list 'eglot-server-programs
               '((typescript-ts-mode tsx-ts-mode js-ts-mode)
                 . ("typescript-language-server" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((rust-ts-mode) . ("rust-analyzer")))
  (add-to-list 'eglot-server-programs
               '((go-ts-mode) . ("gopls")))
  (add-to-list 'eglot-server-programs
               '((lua-mode) . ("lua-language-server")))
  (add-to-list 'eglot-server-programs
               '((tex-mode) . ("texlab")))
  (add-to-list 'eglot-server-programs
               '((web-mode) . ("svelteserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((html-mode) . ("vscode-html-language-server" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((css-ts-mode) . ("vscode-css-language-server" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((json-ts-mode) . ("vscode-json-language-server" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((yaml-mode) . ("yaml-language-server" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((sh-mode bash-ts-mode) . ("bash-language-server" "start")))
  (add-to-list 'eglot-server-programs
               '((markdown-mode) . ("marksman" "server"))))

;; Optional JSON-RPC acceleration.  Eglot works normally without the booster.
(with-eval-after-load 'eglot
  (when (and (executable-find "emacs-lsp-booster")
             (require 'eglot-booster nil t)
             (fboundp 'eglot-booster-mode))
    (eglot-booster-mode 1)))

;; Nix provides every grammar through treesit-grammars.with-all-grammars.
;; Svelte uses web-mode as its editing major mode and the Svelte language server.
(use-package nix-mode
  :ensure nil
  :mode "\\.nix\\'")

(use-package web-mode
  :ensure nil
  :mode "\\.svelte\\'"
  :custom
  (web-mode-markup-indent-offset 2)
  (web-mode-code-indent-offset 2)
  (web-mode-css-indent-offset 2))

(use-package markdown-mode
  :ensure nil
  :mode "\\.md\\'")

(use-package yaml-mode
  :ensure nil
  :mode "\\.ya?ml\\'")

(use-package lua-mode
  :ensure nil
  :mode "\\.lua\\'")

(use-package dockerfile-mode
  :ensure nil
  :mode "Dockerfile\\'" )

(use-package yasnippet
  :ensure nil
  :hook (prog-mode . yas-minor-mode))

(use-package rainbow-delimiters
  :ensure nil
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package flymake
  :ensure nil
  :hook (prog-mode . flymake-mode))

;; Sensible C-family defaults; no IDE-specific project layout is assumed.
(defun rover/c-family-style ()
  "Set a compact four-space C and C++ style."
  (setq-local c-basic-offset 4
              c-ts-mode-indent-offset 4
              indent-tabs-mode nil))
(add-hook 'c-mode-common-hook #'rover/c-family-style)
(add-hook 'c-ts-mode-hook #'rover/c-family-style)
(add-hook 'c++-ts-mode-hook #'rover/c-family-style)

(defun rover/formatter-command ()
  "Return the external formatter command for the current buffer, or nil."
  (let ((file (or buffer-file-name
                  (expand-file-name
                   (format "stdin.%s" (symbol-name major-mode))
                   default-directory))))
    (cond
     ((derived-mode-p 'c-mode 'c++-mode 'c-ts-mode 'c++-ts-mode)
      (list "clang-format" (concat "--assume-filename=" file)))
     ((derived-mode-p 'python-mode 'python-ts-mode)
      '("ruff" "format" "-"))
     ((derived-mode-p 'nix-mode)
      '("nixfmt"))
     ((derived-mode-p 'lua-mode)
      '("stylua" "-"))
     ((derived-mode-p 'sh-mode 'bash-ts-mode)
      '("shfmt" "-i" "4"))
     ((derived-mode-p 'rust-ts-mode)
      '("rustfmt" "--emit" "stdout"))
     ((derived-mode-p 'go-ts-mode)
      '("gofmt"))
     ((derived-mode-p 'js-ts-mode 'typescript-ts-mode 'tsx-ts-mode
                       'json-ts-mode 'css-ts-mode 'html-mode
                       'markdown-mode 'yaml-mode)
      (list "prettier" "--stdin-filepath" file)))))

(defun rover/format-buffer ()
  "Format the current buffer with its language tool, or fall back to Eglot."
  (interactive)
  (let* ((command (rover/formatter-command))
         (program (car command))
         (arguments (cdr command)))
    (cond
     ((and program (executable-find program))
      (save-restriction
        (widen)
        (let ((original (buffer-string))
              (position (point))
              status)
          (setq status
                (apply #'call-process-region
                       (point-min) (point-max) program t t nil arguments))
          (if (and (integerp status) (zerop status))
              (progn
                (goto-char (min position (point-max)))
                (message "Formatted with %s" program))
            (erase-buffer)
            (insert original)
            (goto-char (min position (point-max)))
            (user-error "%s failed with status %s; original buffer restored"
                        program status)))))
     ((and (bound-and-true-p eglot--managed-mode)
           (fboundp 'eglot-format-buffer))
      (eglot-format-buffer))
     (t
      (user-error "No formatter configured for %s" major-mode)))))

;; One formatting command, backed by the tools already installed through Nix.
(global-set-key (kbd "C-c f") #'rover/format-buffer)

;; Use Tree-sitter TypeScript modes when available.  Svelte is handled by
;; web-mode above, not by a second LSP client.
(when (fboundp 'typescript-ts-mode)
  (add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode)))
(when (fboundp 'js-ts-mode)
  (add-to-list 'auto-mode-alist '("\\.js\\'" . js-ts-mode)))
(when (fboundp 'json-ts-mode)
  (add-to-list 'auto-mode-alist '("\\.json\\'" . json-ts-mode)))
(when (fboundp 'go-ts-mode)
  (add-to-list 'auto-mode-alist '("\\.go\\'" . go-ts-mode)))
(when (fboundp 'rust-ts-mode)
  (add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-ts-mode)))
(when (fboundp 'tsx-ts-mode)
  (add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode)))
(when (fboundp 'js-ts-mode)
  (add-to-list 'auto-mode-alist '("\\.jsx\\'" . js-ts-mode)))

;; ---------------------------------------------------------------------------
;; Notes: keep the useful Org basics without a second framework.
;; ---------------------------------------------------------------------------

(setq org-directory (expand-file-name "~/org/")
      org-agenda-files (list org-directory)
      org-default-notes-file (expand-file-name "inbox.org" org-directory)
      org-log-done 'time
      org-ellipsis " ▾"
      org-hide-emphasis-markers t
      org-capture-templates
      `(("t" "Task" entry (file+headline ,org-default-notes-file "Tasks")
         "* TODO %?\n  %U\n")
        ("n" "Note" entry (file+headline ,org-default-notes-file "Notes")
         "* %?\n  %U\n")))
(make-directory org-directory t)

(use-package org
  :ensure nil
  :bind (("C-c A" . org-agenda)
         ("C-c n" . org-capture))
  :hook (org-mode . visual-line-mode))

;; ---------------------------------------------------------------------------
;; Git, search, and documentation.
;; ---------------------------------------------------------------------------

(use-package magit
  :ensure nil
  :bind (("C-x g" . magit-status))
  :custom (magit-diff-refine-hunk 'all))

(use-package diff-hl
  :ensure nil
  :hook (after-init . global-diff-hl-mode)
  :config
  (require 'diff-hl-flydiff)
  (diff-hl-flydiff-mode 1))

(use-package help
  :ensure nil
  :custom (help-window-select t))

(message "RoVeR's Emacs is ready.")

;;; init.el ends here
