;;; modules/tools/auto-save.el --- Auto-save configuration -*- lexical-binding: t; -*-

(setq auto-save-default nil
      auto-save-no-message t
      auto-save-include-big-deletions t
      auto-save-list-file-prefix (expand-file-name "autosave/" user-emacs-directory)
      tramp-auto-save-directory (expand-file-name "tramp-autosave/" user-emacs-directory)
      kill-buffer-delete-auto-save-files t)

;;; modules/tools/auto-save.el ends here
