;;; writing.el --- Distraction-free writing mode and dictionary/thesaurus tools -*- lexical-binding: t; -*-

(use-package olivetti
  :ensure t
  :defer t
  :custom
  (olivetti-body-width 100))

(defvar-local my/zen--saved-cursor-type nil
  "Cursor type saved prior to enabling `my/zen-mode'.")

(defvar-local my/zen--saved-face-remapping nil
  "Face remapping cookie saved prior to enabling `my/zen-mode'.")

(defun my/zen-mode ()
  "Toggle a distraction-free writing environment using `olivetti-mode'."
  (interactive)
  (require 'olivetti)
  (if (bound-and-true-p olivetti-mode)
      (progn
        (olivetti-mode -1)
        (display-line-numbers-mode 1)
        (hl-line-mode 1)
        (text-scale-set 0)
        (when my/zen--saved-cursor-type
          (setq cursor-type my/zen--saved-cursor-type)
          (setq my/zen--saved-cursor-type nil))
        (when my/zen--saved-face-remapping
          (face-remap-remove-relative my/zen--saved-face-remapping)
          (setq my/zen--saved-face-remapping nil)))
    (progn
      (setq my/zen--saved-cursor-type cursor-type)
      (setq my/zen--saved-face-remapping
            (face-remap-add-relative 'default
                                     :family "Merriweather"
                                     :height 1.15))
      (olivetti-mode 1)
      (display-line-numbers-mode -1)
      (hl-line-mode -1)
      (text-scale-set 1)
      (setq cursor-type 'bar))))

(use-package dictionary
  :ensure nil
  :custom
  (dictionary-server "dict.org"))

(use-package powerthesaurus
  :ensure t)

;; Automatic RTL/LTR paragraph direction per paragraph in prose buffers
(add-hook 'org-mode-hook (lambda () (setq-local bidi-paragraph-direction nil)))
(add-hook 'text-mode-hook (lambda () (setq-local bidi-paragraph-direction nil)))

;;; writing.el ends here
