;;; early-init.el --- Fast, quiet startup -*- lexical-binding: t; -*-

;; Keep startup GC inexpensive, then restore normal values in init.el.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6
      package-enable-at-startup nil
      frame-inhibit-implied-resize t
      inhibit-startup-screen t
      inhibit-startup-message t
      inhibit-startup-echo-area-message user-login-name)

;; Remove the default GUI chrome before the first frame is drawn.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars . nil) default-frame-alist)
(push '(horizontal-scroll-bars . nil) default-frame-alist)

;; Catppuccin Mocha startup colours prevent the white flash.
(push '(background-color . "#1e1e2e") default-frame-alist)
(push '(foreground-color . "#cdd6f4") default-frame-alist)

;; NixOS / Hyprland friendly font.
(push '(font . "JetBrainsMono Nerd Font-14") default-frame-alist)

;; Avoid resizing the frame repeatedly while the UI initializes.
(setq frame-resize-pixelwise t
      frame-inhibit-implied-resize t)

;;; early-init.el ends here
