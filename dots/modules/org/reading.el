;;; reading.el --- EPUB, Calibre library, and PDF reader setup -*- lexical-binding: t; -*-

(use-package nov
  :ensure t
  :defer t
  :after olivetti
  :init
  (setq large-file-warning-threshold (* 50 1024 1024))
  (add-to-list 'auto-mode-alist '("\\.epub\\'" . nov-mode))
  :config
  (let ((bsdtar (executable-find "bsdtar")))
    (if bsdtar
        (setq nov-unzip-program bsdtar
              nov-unzip-args '("-xC" directory "-f" filename))
      (setq nov-unzip-program (executable-find "unzip"))))

  (defun my/nov-setup ()
    "Format EPUB reading buffers with variable-pitch typography and centered margins."
    (face-remap-add-relative 'variable-pitch
                             :family "Merriweather"
                             :height 1.25)
    (buffer-face-mode 1)
    (setq-local line-spacing 0.25
                olivetti-body-width 85)
    (visual-line-mode 1)
    (olivetti-mode 1))

  (add-hook 'nov-mode-hook #'my/nov-setup))

(use-package calibredb
  :ensure t
  :defer t
  :commands calibredb
  :config
  (setq calibredb-root-dir "~/Library"
        calibredb-db-dir (expand-file-name "metadata.db" calibredb-root-dir)
        calibredb-library-alist '(("~/Library"))
        calibredb-format-all-the-icons t))

(use-package pdf-tools
  :ensure t
  :defer t
  :magic ("%PDF" . pdf-view-mode)
  :config
  (pdf-tools-install :no-query)
  (setq pdf-view-display-size 'fit-page
        pdf-view-continuous t
        pdf-view-midnight-colors '("#d4c9a8" . "#1c1c1c")
        pdf-annot-activate-created-annotations t)
  (add-hook 'pdf-view-mode-hook
            (lambda ()
              (pdf-view-midnight-minor-mode 1)
              (setq-local mode-line-format nil))))

(use-package saveplace-pdf-view
  :ensure t
  :demand t
  :after pdf-tools
  :config
  (save-place-mode 1))

;;; reading.el ends here
