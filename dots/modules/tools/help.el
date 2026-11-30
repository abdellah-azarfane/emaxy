;; modules/tools/help.el --- Help & apropos configuration -*- lexical-binding: t; -*-

(use-package help
  :ensure nil
  :custom
  (apropos-do-all t)
  (help-enable-completion-autoload nil)
  (help-enable-autoload nil)
  (help-enable-symbol-autoload nil)
  (help-window-select t))

;;; modules/tools/help.el ends here
