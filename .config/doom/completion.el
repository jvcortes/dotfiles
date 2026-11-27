;;; completion.el -*- lexical-binding: t; -*-

;; Keep Eglot completion first, while Cape supplies both English dictionary
;; words and buffer words as additional Corfu sources.  This Calibre list has 3,000 common
;; English words and is available without installing a spell-checker package.
(setq cape-dict-file "/usr/share/calibre/common-english-words.txt"
      cape-dict-limit 100)
(after! eglot
  (after! cape
    (defun my/eglot-enable-dictionary-completion ()
      "Add dictionary candidates to the current Eglot completion source."
      (unless (bound-and-true-p my/eglot-dictionary-completion-enabled)
        (setq-local completion-at-point-functions
                    (mapcar (lambda (capf)
                              (if (eq capf #'eglot-completion-at-point)
                                  (cape-capf-super #'eglot-completion-at-point
                                                   #'cape-dict
                                                   #'cape-dabbrev)
                                capf))
                            completion-at-point-functions))
        (setq-local my/eglot-dictionary-completion-enabled t)))
    (add-hook 'eglot-managed-mode-hook #'my/eglot-enable-dictionary-completion)))

;; Org-roam handles completion inside explicit links.  Add dictionary and
;; buffer-word sources after Org's context-specific CAPFs for ordinary prose.
(defun my/org-enable-dictionary-completion ()
  "Add dictionary completion to an Org buffer."
  (unless (bound-and-true-p my/org-dictionary-completion-enabled)
    (require 'cape)
    (let ((capfs (delq #'ispell-completion-at-point
                        (delq #'my/nvim-spell-completion-at-point
                              (delq t (copy-sequence completion-at-point-functions))))))
      (setq-local completion-at-point-functions
                  (append capfs
                          (list (cape-capf-super #'cape-dict #'cape-dabbrev) t)))
      (setq-local my/org-dictionary-completion-enabled t))))
(add-hook 'org-mode-hook #'my/org-enable-dictionary-completion t)
