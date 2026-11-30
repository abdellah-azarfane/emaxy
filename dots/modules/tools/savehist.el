;;; modules/tools/savehist.el --- Minibuffer & history persistence -*- lexical-binding: t; -*-

(use-package savehist
  :ensure nil
  :hook (after-init . savehist-mode)
  :custom
  (history-length 300)
  (savehist-save-minibuffer-history t)
  (savehist-additional-variables
   '(kill-ring
     register-alist
     mark-ring
     global-mark-ring
     search-ring
     regexp-search-ring)))

;;; modules/tools/savehist.el ends her
