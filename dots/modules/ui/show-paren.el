;;; modules/ui/show-paren.el --- Matching parenthesis highlight -*- lexical-binding: t; -*-

(use-package paren
  :ensure nil
  :hook (after-init . show-paren-mode)
  :custom
  (show-paren-delay 0.1)
  (show-paren-highlight-openparen t)
  (show-paren-when-point-inside-paren t)
  (show-paren-when-point-in-periphery t))

;;; modules/ui/show-paren.el ends here
