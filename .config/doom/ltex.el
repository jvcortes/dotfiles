;;; ltex.el -*- lexical-binding: t; -*-

(require 'eglot)

;; LTeX+ provides LanguageTool-based spelling and grammar diagnostics for Org.
;; Keep the configuration buffer-local so programming language servers don't
;; receive LTeX-specific settings.
(setq eglot-server-programs
      (assq-delete-all 'org-mode eglot-server-programs))
(add-to-list 'eglot-server-programs
             '(org-mode . ("/home/neon/.local/bin/ltex-ls-plus")))

(defun my/ltex-workspace-configuration (server)
  "Return LTeX+ settings for SERVER's project.

The workspace dictionary remains a plain, one-word-per-line file.  Eglot sends
its contents as the standard LSP dictionary value, which works without relying
on VS Code's external-file management protocol.
"
  (when (equal (plist-get (eglot--server-info server) :name) "ltex-ls-plus")
    (let* ((dictionary-file
            (expand-file-name ".ltex/dictionary.en-US.txt"
                              (project-root (eglot--project server))))
           (words (if (file-readable-p dictionary-file)
                      (vconcat (split-string
                                (with-temp-buffer
                                  (insert-file-contents dictionary-file)
                                  (buffer-string))
                                "[\n\r]+" t))
                    [])))
      `(:ltex
        (:language "en-US"
         :dictionary (:en-US ,words))))))

(setq-default eglot-workspace-configuration #'my/ltex-workspace-configuration)

(defun my/ltex-enable-for-org ()
  "Start LTeX+ in the current Org buffer."
  (eglot-ensure))

(add-hook 'org-mode-hook #'my/ltex-enable-for-org)
