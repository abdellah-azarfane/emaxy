;;; modules/ui/frames-windows.el --- Frame & window settings -*- lexical-binding: t; -*-

(setq which-func-update-delay 1.0
      idle-update-delay which-func-update-delay
      window-resize-pixelwise nil
      resize-mini-windows 'grow-only
      window-divider-default-bottom-width 1
      window-divider-default-places t
      window-divider-default-right-width 1
      redisplay-skip-fontification-on-input t)

(add-hook 'after-init-hook #'window-divider-mode)

;;; modules/ui/frames-windows.el ends here
