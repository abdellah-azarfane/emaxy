;;; modules/dev/xref.el --- Xref completion UI -*- lexical-binding: t; -*-

(use-package xref
  :ensure nil
  :custom
  (xref-show-definitions-function 'xref-show-definitions-completing-read)
  (xref-show-xrefs-function 'xref-show-definitions-completing-read))

;;; modules/dev/xref.el ends here
