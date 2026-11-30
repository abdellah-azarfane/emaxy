;;; modules/tools/recentf.el --- Recent files tracking -*- lexical-binding: t; -*-

(use-package recentf
  :ensure nil
  :hook (after-init . recentf-mode)
  :custom
  (recentf-max-saved-items 300)
  (recentf-max-menu-items 15)
  (recentf-auto-cleanup 'mode)
  (recentf-exclude nil))

;;; modules/tools/recentf.el ends here
