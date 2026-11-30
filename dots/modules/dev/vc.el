;;; modules/dev/vc.el --- Version control settings -*- lexical-binding: t; -*-

(use-package vc
  :ensure nil
  :custom
  (vc-git-print-log-follow t)
  (vc-make-backup-files nil)
  (vc-git-diff-switches '("--histogram")))

;;; modules/dev/vc.el ends here
