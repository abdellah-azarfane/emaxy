;;; core/frame.el --- Early frame & startup display setup -*- lexical-binding: t; -*-

(defun emaxy--reset-inhibit-redisplay ()
  "Re-enable redisplay after initial command."
  (setq-default inhibit-redisplay nil)
  (remove-hook 'post-command-hook #'emaxy--reset-inhibit-redisplay))

(when (and emaxy-inhibit-redisplay-during-startup
           (not (daemonp))
           (not noninteractive)
           (not emaxy-debug))
  (setq-default inhibit-redisplay t)
  (add-hook 'post-command-hook #'emaxy--reset-inhibit-redisplay -100))

(defun emaxy--reset-inhibit-message ()
  "Re-enable startup messages after initial command."
  (setq-default inhibit-message nil)
  (remove-hook 'post-command-hook #'emaxy--reset-inhibit-message))

(when (and emaxy-inhibit-message-during-startup
           (not (daemonp))
           (not noninteractive)
           (not emaxy-debug))
  (setq-default inhibit-message t)
  (add-hook 'post-command-hook #'emaxy--reset-inhibit-message -100))

(when (and emaxy-inhibit-mode-line-during-startup
           (not (daemonp))
           (not noninteractive)
           (not emaxy-debug))
  (put 'mode-line-format
       'initial-value (default-toplevel-value 'mode-line-format))
  (setq-default mode-line-format nil)
  (dolist (buf (buffer-list))
    (with-current-buffer buf
      (setq mode-line-format nil))))

(defun emaxy--startup-load-user-init-file (fn &rest args)
  "Restore inhibited display/message/mode-line states around FN and ARGS."
  (unwind-protect
      (apply fn args)
    (when emaxy-inhibit-message-during-startup
      (setq-default inhibit-message nil))
    (when emaxy-inhibit-redisplay-during-startup
      (setq-default inhibit-redisplay nil))
    (when emaxy-inhibit-mode-line-during-startup
      (unless (default-toplevel-value 'mode-line-format)
        (setq-default mode-line-format (get 'mode-line-format
                                            'initial-value))))))

(advice-add 'startup--load-user-init-file :around
            #'emaxy--startup-load-user-init-file)

(setq frame-title-format emaxy-frame-title-format
      icon-title-format emaxy-frame-title-format
      inhibit-splash-screen t)

(unless (memq 'menu-bar emaxy-ui-features)
  (push '(menu-bar-lines . 0) default-frame-alist)
  (unless (memq window-system '(mac ns))
    (setq menu-bar-mode nil)))

(defun emaxy--setup-toolbar (&rest _)
  "Restore `tool-bar-setup' after initial load."
  (when (fboundp 'tool-bar-setup)
    (advice-remove 'tool-bar-setup #'ignore)
    (when (bound-and-true-p tool-bar-mode)
      (funcall 'tool-bar-setup))))

(when (and (not (daemonp)) (not noninteractive) (fboundp 'tool-bar-setup))
  (advice-add 'tool-bar-setup :override #'ignore)
  (advice-add 'startup--load-user-init-file :after #'emaxy--setup-toolbar))

(unless (memq 'tool-bar emaxy-ui-features)
  (push '(tool-bar-lines . 0) default-frame-alist)
  (setq tool-bar-mode nil))

(setq default-frame-scroll-bars 'right
      scroll-bar-mode nil)
(push '(vertical-scroll-bars) default-frame-alist)
(push '(horizontal-scroll-bars) default-frame-alist)
(add-to-list 'default-frame-alist '(alpha-background . 95))

(unless (memq 'tooltips emaxy-ui-features)
  (when (bound-and-true-p tooltip-mode)
    (tooltip-mode -1)))

(unless (memq 'dialogs emaxy-ui-features)
  (setq use-file-dialog nil
        use-dialog-box nil))

;;; core/frame.el ends here
