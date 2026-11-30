;;; early-init.el --- Emaxy Early Init -*- lexical-binding: t; -*-

;;; Code:
(setq package-enable-at-startup nil)
;; Safety
(if (fboundp 'emaxy-load-file)
    (emaxy-load-file "core/defaults.el")
  (load (expand-file-name "core/defaults.el" user-emacs-directory)
        nil (not (bound-and-true-p emaxy-debug))))

;; variables
(defvar emaxy--gc-cons-threshold gc-cons-threshold)
(defvar emaxy--gc-cons-percentage gc-cons-percentage)

(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 1.0)

(defvar emaxy-debug (bound-and-true-p init-file-debug)
  "Non-nil when Emacs is started with `--debug-init'.")

(defvar emaxy-gc-cons-threshold (* 32 1024 1024)
  "Value to which `gc-cons-threshold' is restored after startup.")

(defvar emaxy-gc-cons-percentage 0.1
  "Value to which `gc-cons-percentage' is restored after startup.")

(defvar emaxy-gc-restore-delay nil
  "Optional delay in seconds after startup before restoring GC thresholds.")

(defvar emaxy-ui-features '()
  "List of UI features to keep enabled rather than disabled at startup.")

(defvar emaxy-frame-title-format "%b – Emaxy"
  "Title format for graphical and iconified frames.")

(defvar emaxy-optimize-file-name-handler-alist t
  "When non-nil, optimize `file-name-handler-alist' during startup.")

(defvar emaxy-inhibit-mode-line-during-startup t
  "When non-nil, hide the mode line during startup.")

(defvar emaxy-inhibit-redisplay-during-startup nil
  "When non-nil, suppress redisplay until the first post-command hook.")

(defvar emaxy-inhibit-message-during-startup nil
  "When non-nil, suppress echo area messages during startup.")

(setq load-prefer-newer t
      debug-on-error emaxy-debug
      custom-theme-directory (expand-file-name "themes/" user-emacs-directory)
      custom-file (expand-file-name "customs.el" user-emacs-directory))
(add-hook 'elpaca-after-init-hook (lambda () (load custom-file 'noerror)))

(defun emaxy-load-file (rel-path &optional nosuffix)
  "Load REL-PATH relative to `user-emacs-directory' quietly unless debugging."
  (let ((file (expand-file-name rel-path user-emacs-directory)))
    (when (file-exists-p file)
      (load file :noerror (not emaxy-debug) nosuffix))))
;; MUST
(emaxy-load-file "core/perf.el")
(emaxy-load-file "core/frame.el")
(emaxy-load-file "core/elpaca.el")

(defun emaxy--restore-gc-values ()
  "Restore `gc-cons-threshold' and `gc-cons-percentage'."
  (setq gc-cons-threshold emaxy-gc-cons-threshold
        gc-cons-percentage emaxy-gc-cons-percentage))

(defun emaxy--restore-gc ()
  "Restore GC settings immediately or after `emaxy-gc-restore-delay'."
  (if emaxy-gc-restore-delay
      (run-with-timer emaxy-gc-restore-delay nil #'emaxy--restore-gc-values)
    (emaxy--restore-gc-values)))

(add-hook 'emacs-startup-hook #'emaxy--restore-gc 105)

;; Local variables:
;; byte-compile-warnings: (not obsolete free-vars)
;; End:

;; Fallback
 (unless (fboundp 'emaxy-load-file)
  (defun emaxy-load-file (rel-path &optional nosuffix)
    "Load REL-PATH relative to `user-emacs-directory' quietly unless debugging."
    (let ((file (expand-file-name rel-path user-emacs-directory)))
      (when (file-exists-p file)
        (load file :noerror (not (bound-and-true-p emaxy-debug)) nosuffix)))))

;;; early-init.el ends here
