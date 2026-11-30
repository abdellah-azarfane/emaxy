;;; modules/dev/comint.el --- Comint buffer settings -*- lexical-binding: t; -*-

(use-package comint
  :ensure nil
  :custom
  (ansi-color-for-comint-mode t)
  (comint-prompt-read-only t)
  (comint-buffer-maximum-size 4096))

;;; modules/dev/comint.el ends here
