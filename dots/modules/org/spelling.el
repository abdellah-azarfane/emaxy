;;; spelling.el --- Hunspell EN/FR spell checking -*- lexical-binding: t; -*-

(require 'cl-lib)

(use-package ispell
  :ensure nil
  :config
  (setq ispell-program-name "hunspell"
        ispell-dictionary "fr-toutesvariantes"
        ispell-silently-savep t))

(defun my/toggle-ispell-lang ()
  "Toggle Hunspell dictionary between French and English."
  (interactive)
  (let* ((current (or ispell-current-dictionary ispell-dictionary))
         (next (if (string= current "fr-toutesvariantes") "en_US" "fr-toutesvariantes")))
    (ispell-change-dictionary next)
    (message "Active dictionary: %s" next)))

(use-package flyspell
  :ensure nil
  :hook ((text-mode . flyspell-mode)
         (prog-mode . flyspell-prog-mode))
  :custom
  (flyspell-issue-message-flag nil)
  :config
  (setq flyspell-prog-text-faces
        (cl-remove-if (lambda (f) (memq f '(font-lock-string-face
                                            font-lock-doc-face)))
                      flyspell-prog-text-faces)))

(setq text-mode-ispell-word-completion nil)

(use-package flyspell-correct
  :ensure t
  :after flyspell
  :bind (:map flyspell-mode-map
              ("C-;" . flyspell-correct-wrapper)))

;;; spelling.el ends here
