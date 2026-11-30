;;; core/perf.el --- Startup & runtime performance tuning -*- lexical-binding: t; -*-

(setq garbage-collection-messages emaxy-debug)

(if (and (featurep 'native-compile)
         (fboundp 'native-comp-available-p)
         (native-comp-available-p))
    (setq package-native-compile t)
  (setq features (delq 'native-compile features)))

(setq native-comp-warning-on-missing-source emaxy-debug
      native-comp-async-report-warnings-errors (if emaxy-debug 'silent 'silent)
      jka-compr-verbose emaxy-debug
      byte-compile-warnings emaxy-debug
      byte-compile-verbose emaxy-debug)

(set-language-environment "UTF-8")
(set-charset-priority 'unicode)
(setq locale-coding-system 'utf-8
      coding-system-for-read 'utf-8
      coding-system-for-write 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(set-selection-coding-system 'utf-8)
(prefer-coding-system 'utf-8)

(setq default-input-method nil
      read-process-output-max (* 2 1024 1024)
      process-adaptive-read-buffering nil
      ffap-machine-p-known 'reject
      warning-minimum-level (if emaxy-debug :warning :error)
      warning-suppress-types '((lexical-binding))
      ad-redefinition-action 'accept
      inhibit-compacting-font-caches t)

(when emaxy-debug
  (setq message-log-max 16384))

;; PGTK latency fix (Wayland)
(when (boundp 'pgtk-wait-for-event-timeout)
  (setq pgtk-wait-for-event-timeout 0.001))

(when (and (not (daemonp)) (not noninteractive))
  (setq frame-resize-pixelwise t
        frame-inhibit-implied-resize t
        auto-mode-case-fold nil
        inhibit-startup-screen t
        inhibit-startup-echo-area-message user-login-name
        initial-buffer-choice nil
        inhibit-startup-buffer-menu t
        inhibit-x-resources t
        initial-major-mode 'fundamental-mode
        initial-scratch-message nil)

  (setq-default bidi-display-reordering 'left-to-right
                bidi-paragraph-direction 'left-to-right
                bidi-inhibit-bpa t)

  (advice-add 'display-startup-echo-area-message :override #'ignore)
  (advice-add 'display-startup-screen :override #'ignore)

  (unless emaxy-debug
    (unless (eq system-type 'darwin)
      (setq command-line-ns-option-alist nil))
    (unless (memq initial-window-system '(x pgtk))
      (setq command-line-x-option-alist nil))))

(defvar emaxy--old-file-name-handler-alist
  (default-toplevel-value 'file-name-handler-alist))

(defun emaxy--respect-file-handlers (fn args-left)
  "Restore `file-name-handler-alist' when opening files via FN with ARGS-LEFT."
  (let ((file-name-handler-alist (if args-left
                                     emaxy--old-file-name-handler-alist
                                   file-name-handler-alist)))
    (funcall fn args-left)))

(defun emaxy--restore-file-name-handler-alist ()
  "Restore `file-name-handler-alist' after startup."
  (set-default-toplevel-value
   'file-name-handler-alist
   (delete-dups (append file-name-handler-alist
                        emaxy--old-file-name-handler-alist))))

(when (and emaxy-optimize-file-name-handler-alist
           (not (daemonp))
           (not emaxy-debug))
  (set-default-toplevel-value
   'file-name-handler-alist
   (if (locate-file-internal "calc-loaddefs.el" load-path)
       nil
     (list (rassq 'jka-compr-handler emaxy--old-file-name-handler-alist))))
  (put 'file-name-handler-alist 'initial-value emaxy--old-file-name-handler-alist)
  (advice-add 'command-line-1 :around #'emaxy--respect-file-handlers)
  (add-hook 'emacs-startup-hook #'emaxy--restore-file-name-handler-alist 101))

;;; core/perf.el ends here
