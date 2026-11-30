;;; modules/dev/grammars.el --- Tree-sitter, major modes, snippets, Copilot -*- lexical-binding: t; -*-

;; TREESIT (Grammars injected via NixOS extraPackages)
(use-package treesit
  :ensure nil
  :init
  (setq major-mode-remap-alist
        '((c-mode          . c-ts-mode)
          (c++-mode        . c++-ts-mode)
          (c-or-c++-mode   . c-or-c++-ts-mode)
          (python-mode     . python-ts-mode)
          (javascript-mode . js-ts-mode)
          (css-mode        . css-ts-mode)
          (html-mode       . html-ts-mode)
          (sh-mode         . bash-ts-mode)
          (bash-mode       . bash-ts-mode)
          (nix-mode        . nix-ts-mode))))

(dolist (entry '(("\\.rs\\'"  . rust-ts-mode)
                 ("\\.ts\\'"  . typescript-ts-mode)
                 ("\\.tsx\\'" . tsx-ts-mode)))
  (add-to-list 'auto-mode-alist entry))

(use-package nix-ts-mode
  :ensure t
  :mode "\\.nix\\'")

(use-package just-ts-mode
  :ensure t
  :mode "[Jj]ustfile\\'")

(use-package typst-ts-mode
  :ensure t
  :mode "\\.typ\\'"
  :custom
  (typst-ts-watch-options '("--open")))

(use-package tex
  :ensure auctex
  :mode ("\\.tex\\'" . LaTeX-mode)
  :custom
  (TeX-auto-save t)
  (TeX-parse-self t)
  (TeX-PDF-mode t)
  (TeX-view-program-selection '((output-pdf "PDF Tools")))
  (TeX-source-correlate-mode t)
  (TeX-source-correlate-start-server t)
  :hook
  ((LaTeX-mode . LaTeX-math-mode)
   (LaTeX-mode . turn-on-reftex)
   (TeX-after-compilation-finished-functions . TeX-revert-document-buffer)))

;; YASNIPPET
(use-package yasnippet-snippets
  :ensure t)

(use-package yasnippet
  :ensure t
  :after yasnippet-snippets
  :hook ((prog-mode text-mode) . yas-minor-mode)
  :init
  (setq yas-snippet-dirs (list (expand-file-name "snippets" user-emacs-directory))
        yas-verbosity 0)
  :config
  (yas-reload-all))

(use-package yasnippet-capf
  :ensure t
  :custom
  (yasnippet-capf-lookup-by 'key))

(add-hook 'org-mode-hook
          (lambda ()
            (setq-local completion-at-point-functions
                        (list #'yasnippet-capf
                              #'cape-dabbrev
                              #'cape-file
                              #'pcomplete-completions-at-point))))

;; KIND-ICON
(use-package kind-icon
  :ensure t
  :after corfu
  :custom
  (kind-icon-default-face 'corfu-default)
  :config
  (add-to-list 'corfu-margin-formatters #'kind-icon-margin-formatter))

;; GITHUB COPILOT
(use-package copilot
  :ensure t
  :hook (prog-mode . copilot-mode)
  :custom
  (copilot-server-executable "copilot-language-server")
  (copilot-max-char 500000)   ;; raise the size limit (or use most-positive-fixnum to disable)
  :bind (:map copilot-completion-map
              ("C-<tab>" . copilot-accept-completion)
              ("C-TAB"   . copilot-accept-completion)
              ("M-f"     . copilot-accept-completion-by-word)
              ("M-n"     . copilot-next-completion)
              ("M-p"     . copilot-previous-completion)))

;;; modules/dev/grammars.el ends here
