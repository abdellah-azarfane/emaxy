;;; modules/tools/spelling.el --- Flyspell & Ispell defaults -*- lexical-binding: t; -*-

(use-package flyspell
  :ensure nil
  :custom
  (flyspell-issue-welcome-flag nil)
  (flyspell-issue-message-flag nil))

(use-package ispell
  :ensure nil
  :custom
  (text-mode-ispell-word-completion nil)
  (ispell-silently-savep t))

;;; modules/tools/spelling.el ends here
