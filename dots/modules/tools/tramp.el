;;; modules/tools/tramp.el --- TRAMP remote file settings -*- lexical-binding: t; -*-

(use-package tramp
  :ensure nil
  :custom
  (tramp-verbose 1)
  (tramp-completion-reread-directory-timeout 50))

;;; modules/tools/tramp.el ends here
