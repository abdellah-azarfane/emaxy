;;; modules/dev/eglot.el --- Eglot LSP client configuration -*- lexical-binding: t; -*-

(use-package eglot
  :ensure nil
  :hook ((c-ts-mode          . eglot-ensure)
         (c++-ts-mode        . eglot-ensure)
         (rust-ts-mode       . eglot-ensure)
         (python-ts-mode     . eglot-ensure)
         (js-ts-mode         . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
         (tsx-ts-mode        . eglot-ensure)
         (css-ts-mode        . eglot-ensure)
         (html-ts-mode       . eglot-ensure)
         (nix-ts-mode        . eglot-ensure)
         (typst-ts-mode      . eglot-ensure)
         (LaTeX-mode         . eglot-ensure))
  :bind (:map eglot-mode-map
              ("C-c l a" . eglot-code-actions)
              ("C-c l r" . eglot-rename)
              ("C-c l f" . eglot-format-buffer))
  :custom
  (eglot-autoshutdown t)
  (eglot-events-buffer-config '(:size 0 :format short))
  (eglot-sync-connect nil)
  (eglot-extend-to-xref t)
  (eglot-report-progress (bound-and-true-p emaxy-debug))
  :config
  (add-to-list 'eglot-server-programs '(typst-ts-mode . ("tinymist")))
  (add-to-list 'eglot-server-programs '(nix-ts-mode . ("nil")))
  (add-to-list 'eglot-server-programs '((LaTeX-mode latex-mode) . ("texlab")))
  (add-to-list 'eglot-server-programs
               '((js-ts-mode typescript-ts-mode tsx-ts-mode)
                 . ("typescript-language-server" "--stdio"))))

(use-package eldoc-box
  :ensure t
  :hook (eglot-managed-mode . eldoc-box-hover-at-point-mode)
  :custom
  (eldoc-echo-area-use-multiline-p nil)
  (eldoc-box-max-pixel-width        450)
  (eldoc-box-max-pixel-height       300)
  (eldoc-box-only-multi-line        t)
  (eldoc-box-cleanup-interval       0.5)
  (eldoc-box-fringe-use-same-bg     t))

(defun my/eglot-capf ()
  "Rebuild `completion-at-point-functions' when Eglot manages a buffer."
  (setq-local completion-at-point-functions
              (list (cape-capf-super #'eglot-completion-at-point
                                     #'yasnippet-capf)
                    #'cape-file
                    #'cape-dabbrev)))

(add-hook 'eglot-managed-mode-hook #'my/eglot-capf)

;;; modules/dev/eglot.el ends here
