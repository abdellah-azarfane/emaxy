;;;; core/defaults.el --- Core non-package Emacs defaults -*- lexical-binding: t; -*-

(setq native-comp-async-query-on-exit t
      read-answer-short t)

(if (boundp 'use-short-answers)
    (setq use-short-answers t)
  (advice-add 'yes-or-no-p :override #'y-or-n-p))

(setq undo-limit (* 13 160000)
      undo-strong-limit (* 13 240000)
      undo-outer-limit (* 13 24000000))

(setq enable-recursive-minibuffers t
      minibuffer-prompt-properties
      '(read-only t intangible t cursor-intangible t face minibuffer-prompt))
(add-hook 'minibuffer-setup-hook #'cursor-intangible-mode)

(defalias #'view-hello-file #'ignore)
(setq visible-bell nil
      ring-bell-function #'ignore)

(setq custom-buffer-done-kill t
      whitespace-line-column nil
      truncate-string-ellipsis "…"
      eval-expression-print-length nil
      eval-expression-print-level nil
      remote-file-name-inhibit-cache 50
      imenu-auto-rescan t
      imenu-max-item-length 160
      next-line-add-newlines nil
      bookmark-save-flag 1
      confirm-nonexistent-file-or-buffer nil
      kill-do-not-save-duplicates t)

(dolist (cmd '(list-timers narrow-to-region narrow-to-page
                           upcase-region downcase-region
                           list-threads erase-buffer scroll-left
                           dired-find-alternate-file set-goal-column))
  (put cmd 'disabled nil))

;;; core/defaults.el ends here
