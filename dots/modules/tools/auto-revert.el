;;; modules/tools/auto-revert.el --- Auto-revert configuration -*- lexical-binding: t; -*-

(use-package autorevert
  :ensure nil
  :hook (after-init . global-auto-revert-mode)
  :custom
  (revert-without-query '("."))
  (auto-revert-stop-on-user-input nil)
  (auto-revert-verbose t)
  (global-auto-revert-non-file-buffers t)
  (global-auto-revert-ignore-modes '(Buffer-menu-mode)))

;;; modules/tools/auto-revert.el ends here
