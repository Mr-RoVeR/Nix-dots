;;; init.el --- RoVeR's full-featured, Neovim-inspired Emacs -*- lexical-binding: t; -*-

;;; ============================================================================
;;; 0. STARTUP, CORE DEFAULTS
;;; ============================================================================

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 64 1024 1024)
                  gc-cons-percentage 0.1)))

(setq use-short-answers t
      ring-bell-function #'ignore
      inhibit-startup-screen t
      make-backup-files nil
      auto-save-default t
      auto-save-visited-interval 30
      create-lockfiles nil
      require-final-newline t
      sentence-end-double-space nil
      confirm-kill-processes nil
      scroll-margin 8
      scroll-conservatively 101
      scroll-preserve-screen-position t
      mouse-wheel-progressive-speed nil
      mouse-wheel-scroll-amount '(3 ((shift) . 1))
      frame-title-format '("%b - Emacs")
      tab-width 2
      standard-indent 2
      indent-tabs-mode nil
      fill-column 88
      display-line-numbers-type 'relative
      global-auto-revert-non-file-buffers t
      backup-directory-alist `(("." . ,(expand-file-name "backups/" user-emacs-directory)))
      custom-file (expand-file-name "custom.el" user-emacs-directory))

(when (file-exists-p custom-file)
  (load custom-file 'noerror))

(global-display-line-numbers-mode 1)
(global-auto-revert-mode 1)
(electric-pair-mode 1)
(show-paren-mode 1)
(save-place-mode 1)
(savehist-mode 1)
(recentf-mode 1)
(global-so-long-mode 1)
(delete-selection-mode 1)
(global-visual-line-mode 1)
(column-number-mode 1)
(size-indication-mode 1)
(winner-mode 1)
(repeat-mode 1)
(setq-default truncate-lines t)

;; Keep line numbers out of special buffers.
(dolist (hook '(term-mode-hook
                vterm-mode-hook
                eshell-mode-hook
                shell-mode-hook
                treemacs-mode-hook
                dashboard-mode-hook
                help-mode-hook
                calendar-mode-hook
                org-agenda-mode-hook))
  (add-hook hook (lambda () (display-line-numbers-mode 0))))

;; Sensible defaults for programming.
(add-hook 'prog-mode-hook
          (lambda ()
            (setq-local show-trailing-whitespace t)
            (setq-local comment-auto-fill-only-comments t)
            (display-fill-column-indicator-mode 1)))
(add-hook 'before-save-hook #'delete-trailing-whitespace)

;;; ============================================================================
;;; 1. PACKAGE AVAILABILITY
;;; ============================================================================
;; Packages are intentionally provisioned by Nix/Home Manager. This helper
;; makes optional UI integrations fail gracefully instead of breaking startup.

(require 'cl-lib)

(defun rover/require (feature)
  "Load FEATURE when it is available; return non-nil on success."
  (require feature nil 'noerror))

;;; ============================================================================
;;; 2. EVIL: VIM EVERYWHERE
;;; ============================================================================

(setq evil-want-integration t
      evil-want-keybinding nil
      evil-want-C-u-scroll t
      evil-want-C-i-jump nil
      evil-undo-system 'undo-redo
      evil-kill-on-visual-paste nil
      evil-symbol-word-search t)

(when (rover/require 'evil)
  (evil-mode 1)
  (when (rover/require 'evil-collection)
    (evil-collection-init))
  (when (rover/require 'evil-surround)
    (global-evil-surround-mode 1))
  (when (rover/require 'evil-commentary)
    (evil-commentary-mode 1))
  (when (rover/require 'evil-mc)
    (global-evil-mc-mode 1)))

;; Useful Vim-like behaviour in the minibuffer.
(with-eval-after-load 'evil
  (define-key evil-normal-state-map (kbd "TAB") #'indent-for-tab-command)
  (define-key evil-insert-state-map (kbd "C-a") #'move-beginning-of-line)
  (define-key evil-insert-state-map (kbd "C-e") #'move-end-of-line)
  (define-key evil-normal-state-map (kbd "gD") #'xref-find-definitions)
  (define-key evil-normal-state-map (kbd "gd") #'xref-find-definitions)
  (define-key evil-normal-state-map (kbd "gr") #'xref-find-references)
  (define-key evil-normal-state-map (kbd "gI") #'xref-find-apropos)
  (define-key evil-normal-state-map (kbd "K") #'eldoc)
  (define-key evil-visual-state-map (kbd ">") #'indent-region)
  (define-key evil-visual-state-map (kbd "<") #'indent-region))

;;; ============================================================================
;;; 3. WHICH-KEY + GENERAL: THE SPC COMMAND CENTRE
;;; ============================================================================

(when (rover/require 'which-key)
  (setq which-key-idle-delay 0.25
        which-key-idle-secondary-delay 0.05
        which-key-popup-type 'side-window
        which-key-side-window-location 'bottom
        which-key-side-window-max-height 0.32
        which-key-side-window-max-width 0.5
        which-key-separator " 󰁔 "
        which-key-prefix-prefix "＋"
        which-key-sort-order 'which-key-key-order-alpha
        which-key-max-description-length 36
        which-key-add-column-padding 2
        which-key-show-early-on-C-h t
        which-key-show-transient-maps t)
  (which-key-mode 1))

(when (and (featurep 'evil) (rover/require 'general))
  (general-evil-setup t)

  (general-create-definer rover/leader
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC"
    :global-prefix "C-SPC")

  (general-create-definer rover/local-leader
    :states '(normal visual)
    :keymaps 'override
    :prefix ",")

  ;; Main leader tree. Every prefix has a Which-Key description.
  (rover/leader
    ;; Applications / top-level utilities
    "SPC" '(execute-extended-command :which-key "M-x")
    "."   '(find-file :which-key "find file")
    "'"   '(vterm :which-key "terminal")
    ";"   '(eval-expression :which-key "evaluate elisp")
    "!"   '(shell-command :which-key "shell command")
    "&"   '(async-shell-command :which-key "async shell command")
    "?"   '(help-command :which-key "help")

    ;; Files
    "f"   '(:ignore t :which-key "files")
    "ff"  '(find-file :which-key "find file")
    "fr"  '(consult-recent-file :which-key "recent files")
    "fs"  '(save-buffer :which-key "save file")
    "fS"  '(write-file :which-key "save as")
    "fR"  '(revert-buffer :which-key "reload file")
    "fy"  '(rover/copy-file-path :which-key "copy file path")
    "fd"  '(dired :which-key "directory")
    "fD"  '(delete-file :which-key "delete file")
    "fo"  '(rover/open-config :which-key "open config")
    "fP"  '(project-switch-project :which-key "switch project")

    ;; Buffers
    "b"   '(:ignore t :which-key "buffers")
    "bb"  '(consult-buffer :which-key "switch buffer")
    "bi"  '(ibuffer :which-key "buffer list")
    "bn"  '(next-buffer :which-key "next buffer")
    "bp"  '(previous-buffer :which-key "previous buffer")
    "bd"  '(kill-current-buffer :which-key "kill buffer")
    "bD"  '(kill-buffer :which-key "kill buffer by name")
    "br"  '(revert-buffer :which-key "revert buffer")
    "bs"  '(save-buffer :which-key "save buffer")
    "bK"  '(rover/kill-other-buffers :which-key "kill other buffers")

    ;; Search / navigation
    "s"   '(:ignore t :which-key "search")
    "ss"  '(consult-line :which-key "search in buffer")
    "sS"  '(consult-line-multi :which-key "search open buffers")
    "sp"  '(consult-ripgrep :which-key "search project")
    "sP"  '(project-find-regexp :which-key "project regexp")
    "sf"  '(consult-find :which-key "find files")
    "sg"  '(consult-git-grep :which-key "git grep")
    "sm"  '(consult-mark :which-key "marks")
    "si"  '(consult-imenu :which-key "symbols")
    "sI"  '(consult-imenu-multi :which-key "symbols in project")
    "s/"  '(isearch-forward :which-key "incremental search")
    "s?"  '(isearch-backward :which-key "search backward")
    "sc"  '(isearch-forward :which-key "search")
    "sr"  '(query-replace :which-key "replace")
    "sR"  '(query-replace-regexp :which-key "replace regexp")

    ;; Project management
    "p"   '(:ignore t :which-key "projects")
    "pp"  '(project-switch-project :which-key "switch project")
    "pf"  '(project-find-file :which-key "find project file")
    "pb"  '(project-switch-to-buffer :which-key "project buffer")
    "pd"  '(project-dired :which-key "project directory")
    "pk"  '(project-kill-buffers :which-key "kill project buffers")
    "pc"  '(project-compile :which-key "compile project")
    "p!"  '(project-shell-command :which-key "project shell command")
    "ps"  '(project-shell :which-key "project shell")
    "pR"  '(project-find-regexp :which-key "search project")

    ;; Code / LSP / diagnostics
    "c"   '(:ignore t :which-key "code")
    "ca"  '(eglot-code-actions :which-key "code actions")
    "cr"  '(eglot-rename :which-key "rename symbol")
    "cf"  '(rover/format-buffer :which-key "format buffer")
    "cF"  '(eglot-format-buffer :which-key "format buffer with LSP")
    "cd"  '(xref-find-definitions :which-key "go to definition")
    "cD"  '(xref-find-references :which-key "find references")
    "ci"  '(consult-imenu :which-key "document symbols")
    "cI"  '(consult-imenu-multi :which-key "project symbols")
    "ch"  '(eldoc-doc-buffer :which-key "documentation")
    "cs"  '(flymake-show-buffer-diagnostics :which-key "diagnostics")
    "cS"  '(flymake-show-project-diagnostics :which-key "project diagnostics")
    "ce"  '(flymake-goto-next-error :which-key "next diagnostic")
    "cE"  '(flymake-goto-prev-error :which-key "previous diagnostic")
    "cR"  '(eglot-reconnect :which-key "restart language server")
    "cq"  '(eglot-shutdown :which-key "stop language server")
    "ct"  '(treesit-inspect-node-at-point :which-key "inspect syntax tree")
    "cT"  '(toggle-truncate-lines :which-key "toggle line wrapping")
    "cx"  '(compile :which-key "compile")
    "cX"  '(recompile :which-key "recompile")
    "cg"  '(gdb :which-key "debug with GDB")

    ;; Git
    "g"   '(:ignore t :which-key "git")
    "gg"  '(magit-status :which-key "magit status")
    "gB"  '(magit-blame :which-key "blame")
    "gd"  '(magit-diff-buffer-file :which-key "diff current file")
    "gD"  '(magit-diff-unstaged :which-key "diff unstaged")
    "gl"  '(magit-log-current :which-key "file history")
    "gf"  '(magit-fetch :which-key "fetch")
    "gp"  '(magit-push :which-key "push")
    "gP"  '(magit-pull :which-key "pull")
    "gc"  '(magit-commit-create :which-key "commit")
    "gC"  '(magit-branch-or-checkout :which-key "branch / checkout")
    "gs"  '(magit-stage-file :which-key "stage file")
    "gU"  '(magit-unstage-file :which-key "unstage file")

    ;; Windows / tabs
    "w"   '(:ignore t :which-key "windows")
    "wv"  '(evil-window-vsplit :which-key "vertical split")
    "ws"  '(evil-window-split :which-key "horizontal split")
    "wd"  '(delete-window :which-key "close window")
    "wD"  '(delete-other-windows :which-key "close other windows")
    "ww"  '(other-window :which-key "other window")
    "wh"  '(windmove-left :which-key "focus left")
    "wj"  '(windmove-down :which-key "focus down")
    "wk"  '(windmove-up :which-key "focus up")
    "wl"  '(windmove-right :which-key "focus right")
    "wm"  '(rover/toggle-maximize-window :which-key "maximize / restore")
    "w="  '(balance-windows :which-key "balance windows")
    "wr"  '(winner-undo :which-key "restore layout")
    "wR"  '(winner-redo :which-key "redo layout")
    "wt"  '(tab-bar-new-tab :which-key "new tab")
    "wT"  '(tab-bar-close-tab :which-key "close tab")

    ;; Toggle / UI
    "t"   '(:ignore t :which-key "toggles")
    "tn"  '(display-line-numbers-mode :which-key "line numbers")
    "tw"  '(whitespace-mode :which-key "whitespace")
    "tr"  '(rainbow-mode :which-key "rainbow colours")
    "ti"  '(indent-bars-mode :which-key "indent guides")
    "th"  '(hl-todo-mode :which-key "TODO highlights")
    "tf"  '(display-fill-column-indicator-mode :which-key "fill column")
    "tl"  '(visual-line-mode :which-key "visual line wrap")
    "tt"  '(consult-theme :which-key "choose theme")
    "tm"  '(rover/toggle-maximize-window :which-key "maximize window")
    "te"  '(treemacs :which-key "file explorer")
    "tT"  '(centaur-tabs-mode :which-key "buffer tabs")

    ;; Open tools
    "o"   '(:ignore t :which-key "open")
    "oT"  '(treemacs :which-key "file tree")
    "oc"  '(calc :which-key "calculator")
    "od"  '(dired :which-key "directory")
    "og"  '(magit-status :which-key "git")
    "ot"  '(vterm :which-key "terminal")
    "oe"  '(eshell :which-key "eshell")
    "op"  '(list-processes :which-key "processes")
    "oa"  '(org-agenda :which-key "org agenda")

    ;; Snippets / registers / marks / undo
    "r"   '(:ignore t :which-key "registers")
    "rr"  '(consult-register :which-key "jump to register")
    "rs"  '(copy-to-register :which-key "save to register")
    "rp"  '(insert-register :which-key "paste register")
    "rm"  '(bookmark-set :which-key "set bookmark")
    "rj"  '(bookmark-jump :which-key "jump bookmark")
    "u"   '(vundo :which-key "undo tree")
    "U"   '(undo-redo :which-key "redo")

    ;; Help / package / config
    "h"   '(:ignore t :which-key "help")
    "hf"  '(describe-function :which-key "describe function")
    "hv"  '(describe-variable :which-key "describe variable")
    "hk"  '(describe-key :which-key "describe key")
    "hm"  '(describe-mode :which-key "describe mode")
    "hp"  '(describe-package :which-key "describe package")
    "he"  '(view-echo-area-messages :which-key "messages")
    "hi"  '(info :which-key "info manuals")
    "hc"  '(rover/open-config :which-key "edit config")
    "hR"  '(rover/reload-config :which-key "reload config"))

  ;; Local leader for language/mode-specific commands.
  (rover/local-leader
    "f" '(rover/format-buffer :which-key "format buffer")
    "a" '(eglot-code-actions :which-key "code actions")
    "r" '(eglot-rename :which-key "rename")
    "d" '(xref-find-definitions :which-key "definition")
    "D" '(xref-find-references :which-key "references")
    "h" '(eldoc-doc-buffer :which-key "documentation")
    "s" '(consult-imenu :which-key "symbols")
    "e" '(flymake-show-buffer-diagnostics :which-key "diagnostics")
    "c" '(compile :which-key "compile")
    "t" '(compile :which-key "run build or tests")))

;;; ============================================================================
;;; 4. COMPLETION: VERTICO + ORDERLESS + MARGINALIA + CONSULT + EMBARK
;;; ============================================================================

(when (rover/require 'vertico)
  (vertico-mode 1)
  (setq vertico-cycle t
        vertico-count 15
        vertico-resize t))

(when (rover/require 'orderless)
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides
        '((file (styles partial-completion))
          (project-file (styles partial-completion)))))

(when (rover/require 'marginalia)
  (marginalia-mode 1))

(when (rover/require 'consult)
  (setq consult-narrow-key "<"
        consult-line-numbers-widen t
        consult-async-min-input 2
        consult-async-refresh-delay 0.2
        consult-async-input-throttle 0.2))

(when (rover/require 'embark)
  (setq prefix-help-command #'embark-prefix-help-command)
  (when (rover/require 'embark-consult)
    (add-hook 'embark-collect-mode-hook #'consult-preview-at-point-mode)))

;;; ============================================================================
;;; 5. COMPLETION AT POINT: CORFU + CAPE + YASNIPPET
;;; ============================================================================

(when (rover/require 'corfu)
  (setq corfu-auto t
        corfu-auto-delay 0.15
        corfu-auto-prefix 2
        corfu-cycle t
        corfu-preselect 'prompt
        corfu-on-exact-match nil
        corfu-preview-current nil
        corfu-quit-no-match 'separator)
  (global-corfu-mode 1))

(when (rover/require 'cape)
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-keyword))

(when (rover/require 'yasnippet)
  (yas-global-mode 1)
  (when (rover/require 'yasnippet-snippets)
    (message "Yasnippet snippets loaded")))

;;; ============================================================================
;;; 6. LSP + DIAGNOSTICS + TREE-SITTER + FORMATTING
;;; ============================================================================

;; Eglot is built into modern Emacs. Start it only when a server is configured
;; for the current major mode, avoiding noisy failures in unsupported buffers.
(setq eglot-autoshutdown t
      eglot-events-buffer-size 0
      eglot-sync-connect 3
      eglot-report-progress nil
      eglot-extend-to-xref t)

(defun rover/eglot-ensure-if-configured ()
  "Start Eglot only if the current major mode has a server mapping."
  (when (and (fboundp 'eglot-ensure)
             (cl-some (lambda (entry)
                        (or (eq major-mode (car entry))
                            (and (listp (car entry))
                                 (memq major-mode (car entry)))))
                      eglot-server-programs))
    (eglot-ensure)))

(add-hook 'prog-mode-hook #'rover/eglot-ensure-if-configured)

;; Keep Flymake diagnostics visible and easy to navigate.
(setq flymake-no-changes-timeout 0.5
      flymake-start-on-flymake-mode t
      flymake-show-diagnostics-at-end-of-line nil)

;; Tree-sitter grammars are installed by Nix; don't trigger network installs.
(when (rover/require 'treesit-auto)
  (setq treesit-auto-install nil)
  (global-treesit-auto-mode 1))

;; Formatting is delegated to Nix-provided formatter binaries.
(when (rover/require 'apheleia)
  (apheleia-global-mode 1))

(defun rover/format-buffer ()
  "Format the current buffer when a formatter is available."
  (interactive)
  (cond
   ((and (fboundp 'apheleia-format-buffer)
         (bound-and-true-p apheleia-mode))
    (apheleia-format-buffer))
   ((and (fboundp 'eglot-format-buffer)
         (bound-and-true-p eglot-managed-mode))
    (eglot-format-buffer))
   (t (user-error "No formatter configured for this buffer"))))

;;; ============================================================================
;;; 7. PROGRAMMING QUALITY-OF-LIFE
;;; ============================================================================

(when (rover/require 'rainbow-mode)
  (add-hook 'prog-mode-hook #'rainbow-mode))
(when (rover/require 'indent-bars)
  (add-hook 'prog-mode-hook #'indent-bars-mode))
(when (rover/require 'hl-todo)
  (global-hl-todo-mode 1))
(when (rover/require 'diff-hl)
  (global-diff-hl-mode 1)
  (when (rover/require 'diff-hl-flydiff)
    (diff-hl-flydiff-mode 1)))
  (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh))
(add-hook 'prog-mode-hook #'hs-minor-mode)
(add-hook 'text-mode-hook #'flyspell-mode)

;;; ============================================================================
;;; 8. GIT + PROJECTS
;;; ============================================================================

(when (rover/require 'magit)
  (setq magit-display-buffer-function
        #'magit-display-buffer-same-window-except-diff-v1))

;;; ============================================================================
;;; 9. FILE TREE, TERMINAL, UNDO, BOOKMARKS
;;; ============================================================================

(when (rover/require 'treemacs)
  (setq treemacs-width 32
        treemacs-follow-after-init t
        treemacs-is-never-other-window t
        treemacs-width-is-initially-locked t)
  (when (rover/require 'treemacs-nerd-icons)
    (treemacs-load-theme "nerd-icons")))

(when (rover/require 'vterm)
  (setq vterm-max-scrollback 10000
        vterm-kill-buffer-on-exit nil))

(rover/require 'vundo)

(setq bookmark-save-flag 1
      bookmark-default-file (expand-file-name "bookmarks" user-emacs-directory))

;;; ============================================================================
;;; 10. UI: CATPPUCCIN, MODELlNE, TABS, DASHBOARD
;;; ============================================================================

(when (rover/require 'tokyo-night-theme)
  (setq tokyo-night-theme 'dark)
  (load-theme 'tokyo-night :no-confirm))

(when (rover/require 'doom-modeline)
  (setq doom-modeline-height 28
        doom-modeline-bar-width 4
        doom-modeline-icon t
        doom-modeline-major-mode-icon t
        doom-modeline-buffer-file-name-style 'truncate-upto-project
        doom-modeline-buffer-encoding nil
        doom-modeline-vcs-max-length 24)
  (doom-modeline-mode 1))

(when (rover/require 'centaur-tabs)
  (setq centaur-tabs-style "bar"
        centaur-tabs-set-icons t
        centaur-tabs-set-bar 'under
        centaur-tabs-set-modified-marker t
        centaur-tabs-cycle-scope 'tabs)
  (centaur-tabs-mode 1))

(when (rover/require 'dashboard)
  (setq dashboard-banner-logo-title "RoVeR's Workbench"
        dashboard-startup-banner 'official
        dashboard-center-content t
        dashboard-vertically-center-content t
        dashboard-items '((recents . 8)
                          (projects . 6)
                          (bookmarks . 5))
        dashboard-set-heading-icons t
        dashboard-set-file-icons t)
  (dashboard-setup-startup-hook))

;;; ============================================================================
;;; 11. ORG MODE
;;; ============================================================================

(when (rover/require 'org-modern)
  (add-hook 'org-mode-hook #'org-modern-mode))
(setq org-directory (expand-file-name "~/Org")
      org-hide-emphasis-markers t
      org-startup-indented t
      org-return-follows-link t
      org-src-fontify-natively t
      org-edit-src-content-indentation 0)

;;; ============================================================================
;;; 12. WINDOW / FILE / BUFFER HELPERS
;;; ============================================================================

(defvar rover/window-config-before-maximize nil
  "Window configuration saved before maximizing a window.")

(defun rover/toggle-maximize-window ()
  "Toggle maximizing the selected window and restore the previous layout."
  (interactive)
  (if rover/window-config-before-maximize
      (let ((config rover/window-config-before-maximize))
        (setq rover/window-config-before-maximize nil)
        (set-window-configuration config))
    (setq rover/window-config-before-maximize (current-window-configuration))
    (delete-other-windows)))

(defun rover/copy-file-path ()
  "Copy the current buffer's file path to the kill ring."
  (interactive)
  (unless buffer-file-name
    (user-error "This buffer is not visiting a file"))
  (kill-new (file-truename buffer-file-name))
  (message "Copied: %s" (file-truename buffer-file-name)))

(defun rover/open-config ()
  "Open this Emacs configuration directory."
  (interactive)
  (dired user-emacs-directory))

(defun rover/reload-config ()
  "Reload the main Emacs init file."
  (interactive)
  (load-file (expand-file-name "init.el" user-emacs-directory))
  (message "Emacs configuration reloaded"))

(defun rover/kill-other-buffers ()
  "Kill all buffers except the current one and special buffers."
  (interactive)
  (let ((current (current-buffer)))
    (dolist (buffer (buffer-list))
      (unless (or (eq buffer current)
                  (string-prefix-p " " (buffer-name buffer))
                  (string-prefix-p "*" (buffer-name buffer)))
        (kill-buffer buffer)))))

;; Ctrl+h/j/k/l window navigation, with Emacs help still available via SPC h.
(with-eval-after-load 'evil
  (define-key evil-normal-state-map (kbd "C-h") #'windmove-left)
  (define-key evil-normal-state-map (kbd "C-j") #'windmove-down)
  (define-key evil-normal-state-map (kbd "C-k") #'windmove-up)
  (define-key evil-normal-state-map (kbd "C-l") #'windmove-right)
  (define-key evil-visual-state-map (kbd "C-h") #'windmove-left)
  (define-key evil-visual-state-map (kbd "C-j") #'windmove-down)
  (define-key evil-visual-state-map (kbd "C-k") #'windmove-up)
  (define-key evil-visual-state-map (kbd "C-l") #'windmove-right))

;;; ============================================================================
;;; 13. LANGUAGE MODE DEFAULTS
;;; ============================================================================

;; Prefer spaces and predictable indentation.
(setq-default c-basic-offset 4
              c-ts-mode-indent-offset 4
              python-indent-offset 4
              js-indent-level 2
              typescript-ts-mode-indent-offset 2
              css-indent-offset 2
              sh-basic-offset 2)

(add-hook 'c-mode-common-hook
          (lambda ()
            (setq-local comment-auto-fill-only-comments t)))
(add-hook 'python-mode-hook
          (lambda ()
            (setq-local indent-tabs-mode nil)
            (setq-local tab-width 4)))
(add-hook 'python-ts-mode-hook
          (lambda ()
            (setq-local indent-tabs-mode nil)
            (setq-local tab-width 4)))

;;; ============================================================================
;;; 14. FINAL KEYBINDINGS / GLOBAL QUALITY OF LIFE
;;; ============================================================================

(global-set-key (kbd "<escape>") #'keyboard-escape-quit)
(global-set-key (kbd "M-/") #'completion-at-point)
(global-set-key (kbd "C-x k") #'kill-current-buffer)
(global-set-key (kbd "C-x C-b") #'ibuffer)

;;; init.el ends here
