;;; editing.el --- Core editing, formatting, and delimiter configuration -*- lexical-binding: t; -*-

(use-package apheleia
  :ensure t
  :config
  (apheleia-global-mode 1))

(use-package hl-todo
  :ensure t
  :hook (prog-mode . hl-todo-mode))

(use-package envrc
  :ensure t
  :demand t
  :config
  (envrc-global-mode 1))

(use-package devdocs
  :ensure t
  :bind ("C-h D" . devdocs-lookup))


(setq delete-by-moving-to-trash t
      display-line-numbers-type 'relative)

(let ((auto-save-dir (expand-file-name "auto-save/" user-emacs-directory)))
  (make-directory auto-save-dir t)
  (setq auto-save-file-name-transforms `((".*" ,auto-save-dir t))))

(add-hook 'text-mode-hook #'visual-line-mode)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'hs-minor-mode)
(add-hook 'prog-mode-hook
          (lambda ()
            (add-hook 'before-save-hook #'delete-trailing-whitespace nil t)))

(with-eval-after-load 'elec-pair
  (setq electric-pair-preserve-balance t
        electric-pair-inhibit-predicate #'electric-pair-conservative-inhibit)
  (add-to-list 'electric-pair-pairs '(?\` . ?\`)))
(electric-pair-mode 1)

(add-hook 'org-mode-hook
          (lambda ()
            (setq-local electric-pair-inhibit-predicate
                        (lambda (c)
                          (if (char-equal c ?<)
                              t
                            (funcall (default-value 'electric-pair-inhibit-predicate) c))))))

(with-eval-after-load 'paren
  (setq show-paren-delay 0
        show-paren-style 'parenthesis
        show-paren-when-point-inside-paren t
        show-paren-when-point-in-periphery t))
(show-paren-mode 1)

(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package highlight-defined
  :ensure t
  :hook (emacs-lisp-mode . highlight-defined-mode))

;;; editing.el ends here
