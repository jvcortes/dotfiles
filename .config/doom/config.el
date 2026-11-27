;;; config.el -*- lexical-binding: t; -*-

(load! "appearance")
(load! "completion")
(load! "ltex")
(load! "org-roam")

;; Set before Org is loaded.  Agenda files remain deliberately curated; roam
;; notes are reference material, not an automatically expanding task list.
(setq org-directory (expand-file-name "~/org/")
      org-agenda-files (list (expand-file-name "agenda/personal.org" org-directory)
                             (expand-file-name "agenda/work.org" org-directory)
                             (expand-file-name "agenda/projects.org" org-directory))
      org-default-notes-file (expand-file-name "inbox.org" org-directory)
      org-archive-location (expand-file-name "archive.org::" org-directory)
      ;; Render image links when an Org file opens.  Per-image #+ATTR_ORG
      ;; widths (such as Tasks.org's :width 500) take precedence.
      org-startup-with-inline-images t
      org-image-actual-width nil
      org-log-done 'time
      org-log-into-drawer t
      org-refile-targets '((org-agenda-files :maxlevel . 3)
                           ((expand-file-name "inbox.org" org-directory) :maxlevel . 2))
      org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil)

(after! org
  ;; Keep Org markup readable while editing: markers reappear under point via
  ;; org-appear, but *bold*, /italic/, =verbatim=, and ~code~ render cleanly.
  (setq org-hide-emphasis-markers t
        org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@/!)" "|" "DONE(d!)" "CANCELLED(c@)"))
        org-tag-alist '((:startgroup) ("@work" . ?w) ("@home" . ?h) (:endgroup)
                        ("project" . ?p) ("reading" . ?r))
        org-capture-templates
        `(("t" "Task" entry (file+headline ,(expand-file-name "inbox.org" org-directory) "Tasks")
           "* TODO %?\n%i\n%a" :empty-lines 1)
          ("n" "Note" entry (file+headline ,(expand-file-name "inbox.org" org-directory) "Notes")
           "* %?\n%U\n%i\n%a" :empty-lines 1)
          ("j" "Journal" entry (file+datetree ,(expand-file-name "journal/journal.org" org-directory))
           "* %<%H:%M> %?\n%i\n%a" :empty-lines 1)
          ("p" "Project task" entry (file+headline ,(expand-file-name "agenda/projects.org" org-directory) "Inbox")
           "* TODO %?\n%i\n%a" :empty-lines 1))))

(use-package! org-modern
  :hook (org-mode . org-modern-mode))

(use-package! org-appear
  :hook (org-mode . org-appear-mode))

;; Daemons often visit Org buffers before their first graphical frame exists.
;; Refresh those buffers once a client frame is created so image links display.
(defun my/org-refresh-inline-images (&rest _)
  (dolist (buffer (buffer-list))
    (with-current-buffer buffer
      (when (derived-mode-p 'org-mode)
        (org-display-inline-images)))))
(add-hook 'server-after-make-frame-hook #'my/org-refresh-inline-images)

;; Eglot is built into Emacs.  `use-package!' loads it before configuring the
;; servers; an `after!' block alone never loaded Eglot, so its hooks were absent.
(use-package! eglot
  :hook ((python-base-mode . eglot-ensure)
         (js-base-mode . eglot-ensure)
         (typescript-ts-base-mode . eglot-ensure)
         (lua-mode . eglot-ensure)
         (zig-mode . eglot-ensure))
  :config
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("basedpyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((js-mode js-ts-mode typescript-ts-mode tsx-ts-mode) . ("vtsls" "--stdio")))
  (add-to-list 'eglot-server-programs
               '((lua-mode lua-ts-mode) . ("lua-language-server")))
  (add-to-list 'eglot-server-programs
               '(zig-mode . ("zls"))))

(defun my/javascript-project-uses-biome-p ()
  "Return non-nil when the current project opts into Biome."
  (when-let* ((project (project-current nil))
              (root (project-root project)))
    (or (file-exists-p (expand-file-name "biome.json" root))
        (file-exists-p (expand-file-name "biome.jsonc" root)))))

(defun my/set-javascript-formatter ()
  "Select Biome for configured projects and Prettier everywhere else."
  (setq-local apheleia-formatter
              (if (my/javascript-project-uses-biome-p) 'biome 'prettier)))

(after! apheleia
  (setf (alist-get 'python-mode apheleia-mode-alist) '(isort ruff)
        (alist-get 'python-ts-mode apheleia-mode-alist) '(isort ruff)
        (alist-get 'lua-mode apheleia-mode-alist) 'stylua
        (alist-get 'lua-ts-mode apheleia-mode-alist) 'stylua
        (alist-get 'js-mode apheleia-mode-alist) 'prettier
        (alist-get 'js-ts-mode apheleia-mode-alist) 'prettier
        (alist-get 'typescript-ts-mode apheleia-mode-alist) 'prettier
        (alist-get 'tsx-ts-mode apheleia-mode-alist) 'prettier)
  (dolist (hook '(js-mode-hook js-ts-mode-hook typescript-ts-mode-hook
                  tsx-ts-mode-hook))
    (add-hook hook #'my/set-javascript-formatter))
  (apheleia-global-mode +1))

;; Knowledge-management leader map.  Org-local roam bindings remain under SPC m.
(map! :leader
      (:prefix ("n" . "notes")
       :desc "Capture" "c" #'org-capture
       :desc "Agenda" "a" #'org-agenda
       :desc "Find roam node" "f" #'org-roam-node-find
       :desc "Insert roam node" "i" #'org-roam-node-insert
       :desc "Capture roam node" "n" #'org-roam-capture
       :desc "Toggle backlinks" "b" #'org-roam-buffer-toggle
       (:prefix ("d" . "daily note")
        :desc "Today" "t" #'org-roam-dailies-goto-today
        :desc "Capture today" "T" #'org-roam-dailies-capture-today
        :desc "Go to date" "d" #'org-roam-dailies-goto-date)))
