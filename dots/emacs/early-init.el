;;; early-init.el --- Startup settings -*- lexical-binding: t; -*-

;; Nix owns package installation.  Do not let package.el download or mutate
;; packages behind the system configuration's back.
(setq package-enable-at-startup nil
      package-quickstart nil
      frame-inhibit-implied-resize t
      inhibit-startup-screen t
      gc-cons-threshold (* 128 1024 1024)
      gc-cons-percentage 0.6)

;; Keep startup quiet and give the first frame a little more room.
(setq initial-scratch-message nil
      inhibit-startup-echo-area-message (user-login-name))

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(add-to-list 'default-frame-alist '(alpha-background . 95))
(add-to-list 'default-frame-alist '(cursor-type . box))

;;; early-init.el ends here
