;;; dired.el --- Dired and ls-lsp -*- lexical-binding: t; -*

;;; Dired and ls-lisp

(use-package dired
  :ensure nil
  :commands (dired dired-jump))

(setq dired-free-space nil
      dired-dwim-target t  ; Propose a target for intelligent moving/copying
      dired-deletion-confirmer 'y-or-n-p
      dired-filter-verbose nil
      dired-recursive-deletes 'top
      dired-recursive-copies 'always
      dired-vc-rename-file t
      dired-create-destination-dirs 'ask
      ;; Suppress Dired buffer kill prompt for deleted dirs
      dired-clean-confirm-killing-deleted-buffers nil)

;; This is a higher-level predicate that wraps `dired-directory-changed-p'
;; with additional logic. This `dired-buffer-stale-p' predicate handles remote
;; files, wdired, unreadable dirs, and delegates to dired-directory-changed-p
;; for modification checks.
(setq auto-revert-remote-files nil)
(setq dired-auto-revert-buffer 'dired-buffer-stale-p)

;; dired-omit-mode
(setq dired-omit-verbose nil
      dired-omit-files (concat "\\`[.]\\'"))

(setq ls-lisp-verbosity nil)
(setq ls-lisp-dirs-first t)

;;
(defvar-local my/dired-file-watches nil
  "List of active file-notify watch descriptors for the current Dired buffer.")

(defun my/dired--watch-dir (dir)
  "Register a file-notify change watch on DIR for the current buffer."
  (let ((buf (current-buffer)))
    (when (and (file-directory-p dir)
               (not (cl-some (lambda (w) (equal (nth 1 w) dir))
                             my/dired-file-watches)))
      (push (list (file-notify-add-watch
                   dir
                   '(change)
                   (lambda (_event)
                     (when (buffer-live-p buf)
                       (with-current-buffer buf
                         (if (fboundp 'dirvish-revert)
                             (dirvish-revert nil t)
                           (dired-revert nil t))))))
                  dir)
            my/dired-file-watches))))

(defun my/dired-setup-file-watch ()
  "Watch `default-directory' for changes in the current Dired buffer."
  (my/dired--watch-dir default-directory)
  (add-hook 'kill-buffer-hook #'my/dired-remove-file-watch nil t))

(defun my/dired-remove-file-watch ()
  "Remove all file-notify watches registered for the current buffer."
  (dolist (entry my/dired-file-watches)
    (ignore-errors (file-notify-rm-watch (car entry))))
  (setq my/dired-file-watches nil))

(defun my/dired-watch-subtree (&rest _)
  "Watch directory at point after toggling a Dirvish subtree."
  (let ((dir (dired-get-filename nil t)))
    (when (and dir (file-directory-p dir))
      (my/dired--watch-dir dir))))

(add-hook 'dired-mode-hook #'my/dired-setup-file-watch)
(advice-add 'dirvish-subtree-toggle :after #'my/dired-watch-subtree)

(use-package dired-x
  :ensure nil
  :hook (dired-mode . dired-omit-mode)
  :custom
  (dired-omit-verbose nil)
  (dired-omit-files (concat "\\(?:^\\|/\\)\\.")))

(use-package diredfl
  :ensure t
  :hook (dired-mode . diredfl-mode))

(use-package dirvish
  :ensure t
  :init
  (require 'dired)
  (define-key dired-mode-map (kbd "y") nil)
  (dirvish-override-dired-mode)
  :custom
  (dirvish-attributes '(vc-state subtree-state nerd-icons collapse git-msg file-modes file-time file-size))
  (dirvish-use-mode-line nil)
  (dirvish-use-header-line t)
  (dirvish-header-line-format '(:left (path) :right (free-space)))
  (dirvish-subtree-always-show-state t)
  (dirvish-hide-details '(dirvish))
  (dirvish-reuse-session 'open)
  (dirvish-preview-dispatchers
   '(image gif video audio epub archive pdf))
  :config
  (setq dirvish-yank-keys nil)
  (define-key dirvish-mode-map (kbd "<left>")  #'dired-up-directory)
  (define-key dirvish-mode-map (kbd "<right>") #'dired-find-file)
  (define-key dirvish-mode-map (kbd "<down>")  #'dired-next-line)
  (define-key dirvish-mode-map (kbd "<up>")    #'dired-previous-line)
  (define-key dirvish-mode-map (kbd "TAB")     #'dirvish-subtree-toggle)
  (define-key dirvish-mode-map (kbd "S-TAB")   #'dirvish-subtree-toggle)
  (define-key dired-mode-map (kbd "m")         #'dired-mark)
  (define-key dired-mode-map (kbd "i")         #'wdired-change-to-wdired-mode)
  (define-key dired-mode-map (kbd "u")         #'dired-unmark)
  (define-key dired-mode-map (kbd "D")         #'dired-flag-file-deletion)
  (define-key dired-mode-map (kbd "R")         #'dired-do-rename)
  (define-key dired-mode-map (kbd "C")         #'dired-do-copy)
  (define-key dired-mode-map (kbd "q")         #'dirvish-quit)
  (define-key dired-mode-map (kbd ".")         #'dired-omit-mode)
  (define-key dired-mode-map (kbd "G")         #'revert-buffer))

;;; modules/tools/dired.el ends here
