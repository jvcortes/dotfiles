;;; appearance.el -*- lexical-binding: t; -*-

;; Match ~/.config/foot/foot.ini: Rose Pine with FantasqueSansM Nerd Font Mono.
(setq doom-theme 'doom-rose-pine
      doom-font (font-spec :family "FantasqueSansM Nerd Font Mono" :size 14)
      doom-variable-pitch-font (font-spec :family "FantasqueSansM Nerd Font Mono" :size 14)
      display-line-numbers-type 'relative)

(global-display-line-numbers-mode 1)
