;;; modules/dev/compilation.el --- Compilation mode settings -*- lexical-binding: t; -*-

(use-package compile
  :ensure nil
  :custom
  (compilation-ask-about-save nil)
  (compilation-always-kill t)
  (compilation-scroll-output 'first-error))


(use-package vertico
  :ensure t
  :init
  (vertico-mode 1)
  :custom
  (vertico-cycle t))

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode 1))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package consult
  :ensure t
  :defer t
  :init
  (setq xref-show-xrefs-function       #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :bind
  (("M-g g" . consult-goto-line)
   ("M-s r" . consult-ripgrep)
   ("M-s l" . consult-line)
   ("M-s f" . consult-fd)
   ("M-y"   . consult-yank-pop))
  :config
  (consult-customize
   consult-ripgrep consult-git-grep consult-grep
   consult-bookmark consult-recent-file consult-xref
   :preview-key '(:debounce 0.4 any)))

(use-package embark
  :ensure t
  :bind
  (("C-." . embark-act)))

(use-package embark-consult
  :ensure t
  :after (embark consult)
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package nerd-icons-completion
  :ensure t
  :demand t
  :config
  (nerd-icons-completion-mode)
  (nerd-icons-completion-marginalia-setup))

(use-package corfu
  :ensure t
  :custom
  (corfu-auto          t)
  (corfu-auto-delay    0.1
 (corfu-preview-current t)
  (corfu-auto-prefix   1)
  (corfu-cycle         t)
  (corfu-quit-no-match t)
  :config
  (corfu-popupinfo-mode)
  :init
  (global-corfu-mode)))

(setq text-mode-ispell-word-completion nil)

;; Global fallback capfs for non-eglot buffers; eglot buffers rebuild in eglot.el
(use-package cape
  :ensure t
  :demand t
  :init
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-keyword)
  (add-to-list 'completion-at-point-functions #'cape-elisp-block))

;;; modules/dev/compilation.el ends here
