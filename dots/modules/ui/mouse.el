;;; modules/ui/mouse.el --- Mouse & context menu options -*- lexical-binding: t; -*-

(setq mouse-yank-at-point nil)

(when (memq 'context-menu emaxy-ui-features)
  (when (and (display-graphic-p) (fboundp 'context-menu-mode))
    (add-hook 'after-init-hook #'context-menu-mode)))

;;; modules/ui/mouse.el ends here
