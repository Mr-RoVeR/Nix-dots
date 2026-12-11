;;; config.el -*- lexical-binding: t; -*-

(setq doom-theme 'doom-tokyo-night
      doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 18)
      doom-variable-pitch-font (font-spec :family "Inter" :size 18)
      display-line-numbers-type 'relative
      scroll-margin 8
      treesit-font-lock-level 4)

(custom-set-faces!
  '(font-lock-comment-face :slant italic)
  '(font-lock-keyword-face :slant italic))

(defvar my/opacity 95)
(add-to-list 'default-frame-alist `(alpha-background . ,my/opacity))
(set-frame-parameter nil 'alpha-background my/opacity)

(defun my/toggle-transparency ()
  (interactive)
  (let* ((cur (or (frame-parameter nil 'alpha-background) 100))
         (new (if (< cur 100) 100 my/opacity)))
    (set-frame-parameter nil 'alpha-background new)
    (message "alpha-background: %d" new)))

(after! treemacs
  (setq treemacs-width 30))

(setq-default tab-width 4
              fill-column 88)
(setq evil-want-fine-undo t
      confirm-kill-emacs nil)

(setq projectile-project-search-path '(("~/" . 1) ("~/Documents/" . 2)))
(map! :n "C-h" #'evil-window-left
      :n "C-j" #'evil-window-down
      :n "C-k" #'evil-window-up
      :n "C-l" #'evil-window-right)

(map! :leader
      :desc "Toggle transparency" "t T" #'my/toggle-transparency
      :desc "Org-roam UI"         "n r u" #'org-roam-ui-mode)

(setq shell-file-name (executable-find "bash"))
(setq-default vterm-shell (or (executable-find "fish") (executable-find "bash")))
(after! vterm
  (setq vterm-max-scrollback 10000))

(after! eglot
  (setq eglot-autoshutdown t
        eglot-extend-to-xref t)
  (set-eglot-client! '(python-mode python-ts-mode) '("basedpyright-langserver" "--stdio"))
  (set-eglot-client! 'svelte-mode '("svelteserver" "--stdio"))
  (set-eglot-client! '(web-mode html-mode mhtml-mode html-ts-mode)
                     '("vscode-html-language-server" "--stdio")))

(add-hook 'svelte-mode-local-vars-hook #'lsp! 'append)

(setq flymake-show-diagnostics-at-end-of-line t)

(use-package! flymake-eslint
  :defer t
  :init (setq flymake-eslint-executable-name "eslint_d"))

(defun my/flymake-extra-backends ()
  (cond ((derived-mode-p 'python-base-mode)
         (flymake-ruff-load))
        ((derived-mode-p 'js-base-mode 'js2-mode 'typescript-mode
                         'typescript-ts-base-mode 'web-mode 'svelte-mode)
         (flymake-eslint-enable))))
(add-hook 'eglot-managed-mode-hook #'my/flymake-extra-backends)

(after! apheleia
  (setf (alist-get 'python-mode apheleia-mode-alist) '(ruff-isort ruff)
        (alist-get 'python-ts-mode apheleia-mode-alist) '(ruff-isort ruff)))

(use-package! dape
  :defer t
  :config
  (setq dape-buffer-window-arrangement 'right))

(after! magit
  (setq magit-diff-refine-hunk 'all))

(setq org-directory "~/org/"
      org-roam-directory (file-name-concat org-directory "roam/")
      org-journal-dir (file-name-concat org-directory "journal/")
      org-agenda-files (list org-directory)
      deft-directory org-directory
      deft-recursive t
      rmh-elfeed-org-files (list (file-name-concat org-directory "feeds.org")))

;; Create the Org folders and a starter feed list if they don't exist yet
(dolist (dir (list org-directory org-roam-directory org-journal-dir))
  (make-directory (expand-file-name dir) t))

(let ((feeds (expand-file-name "feeds.org" org-directory)))
  (unless (file-exists-p feeds)
    (with-temp-file feeds
      (insert "* Feeds :elfeed:\n"
              "** https://planet.emacslife.com/atom.xml :emacs:\n"
              "** https://lwn.net/headlines/rss :linux:\n"
              "** https://hnrss.org/frontpage :news:\n"))))

(setq org-ellipsis " ▾"
      org-log-done 'time
      org-pretty-entities t)

(after! org
  (setq org-preview-latex-default-process 'dvisvgm)
  (plist-put org-format-latex-options :scale 1.5))

(use-package! org-roam-ui
  :defer t
  :config
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t))

(after! emms
  (setq emms-source-file-default-directory "~/Music/"))

(after! doom-modeline
  (setq doom-modeline-vcs t
        doom-modeline-vcs-max-length 20))


(after! eglot
  (setq-default eglot-workspace-configuration
                '(:nil
                  (:diagnostics
                   (:flake
                    (:autoArchive t)))))
  )
