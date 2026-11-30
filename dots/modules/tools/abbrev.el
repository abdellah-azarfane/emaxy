;;; modules/tools/abbrev.el --- Abbrev & dabbrev completion -*- lexical-binding: t; -*-

(use-package abbrev
  :ensure nil
  :custom
  (abbrev-file-name (expand-file-name "abbrev_defs" user-emacs-directory))
  (save-abbrevs 'silently))

(use-package dabbrev
  :ensure nil
  :custom
  (dabbrev-upcase-means-case-search t)
  (dabbrev-ignored-buffer-modes
   '(archive-mode image-mode docview-mode tags-table-mode pdf-view-mode))
  (dabbrev-ignored-buffer-regexps
   '("\\` "
     "\\(?:\\(?:[EG]?\\|GR\\)TAGS\\|e?tags\\|GPATH\\)\\(<[0-9]+>\\)?")))

;;; modules/tools/abbrev.el ends here
