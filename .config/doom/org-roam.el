;;; org-roam.el -*- lexical-binding: t; -*-

(after! org-roam
  (setq org-roam-directory (file-truename "~/Notes.org/")
        org-roam-dailies-directory "daily/"
        ;; Keep node completion within explicit Org-roam links so prose can use
        ;; the buffer-word completion source without competing CAPFs.
        org-roam-completion-everywhere nil
        org-roam-capture-templates
        '(("d" "default" plain "%?"
           :if-new (file+head "${slug}.org" "#+title: ${title}\n#+date: %U\n\n")
           :unnarrowed t)
          ("z" "Zig" plain "%?"
           :if-new (file+head "Zig/${slug}.org" "#+title: ${title}\n#+date: %U\n\n")
           :unnarrowed t))
        org-roam-dailies-capture-templates
        '(("d" "default" entry "* %<%H:%M> %?\n"
           :if-new (file+head "%<%Y-%m-%d>.org" "#+title: %<%Y-%m-%d>\n\n")))))
