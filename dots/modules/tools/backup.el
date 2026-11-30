;;; modules/tools/backup.el --- Backup & lockfile settings -*- lexical-binding: t; -*-

(setq create-lockfiles nil
      make-backup-files nil
      backup-directory-alist
      `(("." . ,(expand-file-name "backup" user-emacs-directory)))
      tramp-backup-directory-alist backup-directory-alist
      backup-by-copying-when-linked t
      backup-by-copying t
      delete-old-versions t
      version-control t
      kept-new-versions 5
      kept-old-versions 5)

;;; modules/tools/backup.el ends here
