;;; modules/dev/ediff.el --- Ediff window layout -*- lexical-binding: t; -*-

(use-package ediff
  :ensure nil
  :custom
  (ediff-window-setup-function 'ediff-setup-windows-plain)
  (ediff-split-window-function 'split-window-horizontally))

;;; modules/dev/ediff.el ends here
