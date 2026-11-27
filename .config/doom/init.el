;;; init.el -*- lexical-binding: t; -*-

;; Run `~/.config/emacs/bin/doom sync` after changing this file.
(doom! :completion
       (corfu +orderless)
       vertico

       :ui
       doom
       doom-dashboard
       hl-todo
       modeline
       ophints
       (popup +defaults)
       (vc-gutter +pretty)
       vi-tilde-fringe
       workspaces

       :editor
       (evil +everywhere)
       file-templates
       fold
       snippets

       :emacs
       dired
       electric
       undo
       vc

       :tools
       lookup
       magit
       tree-sitter

       :lang
       emacs-lisp
       (json +tree-sitter)
       (javascript +tree-sitter)
       (lua +tree-sitter)
       markdown
       (org +pretty +roam2)
       (python +tree-sitter)
       sh
       (web +tree-sitter)
       (yaml +tree-sitter)
       (zig +tree-sitter)

       :config
       (default +bindings +smartparens))
