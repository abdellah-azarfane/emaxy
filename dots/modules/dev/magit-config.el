;;; modules/dev/magit-config.el --- Git workflow with Magit and Forge -*- lexical-binding: t; -*-

(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status)
  :config
  ;; Open Magit status full-window and restore previous window layout on exit
  (setq magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1
        magit-bury-buffer-function #'magit-restore-window-configuration)
  ;; Bind lowercase `p` to push in Magit status
  (keymap-set magit-status-mode-map "p" #'magit-push))

(use-package forge
  :ensure t
  :after magit
  :demand t
  :init
  (setq forge-add-default-bindings t))

;;; magit-config.el ends here
