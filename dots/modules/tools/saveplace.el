;;; modules/tools/saveplace.el --- Remember cursor position in files -*- lexical-binding: t; -*-

(use-package saveplace
  :ensure nil
  :hook (after-init . save-place-mode)
  :custom
  (save-place-file (expand-file-name "saveplace" user-emacs-directory))
  (save-place-limit 600))

;;; modules/tools/saveplace.el ends here
