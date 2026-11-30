;;; llms.el --- gptel with local Ollama & Gemini -*- lexical-binding: t; -*-

(defvar my/gptel-ollama nil "Local Ollama backend for gptel.")
(defvar my/gptel-gemini nil "Google Gemini backend for gptel.")

(use-package gptel
  :ensure t
  :bind (("C-c g g" . gptel)
         ("C-c g G" . gptel-menu)
         ("C-c g r" . gptel-rewrite))
  :config
  (setq gptel-default-mode 'org-mode)

  (setq my/gptel-ollama
        (gptel-make-ollama "Ollama"
          :host "localhost:11434"
          :stream t
          :models '(gemma4:e4b
                    qwen2.5-coder:7b)))

  (setq my/gptel-gemini
        (gptel-make-gemini "Gemini"
          :key (lambda () (getenv "GEMINI_API_KEY"))
          :stream t
          :models '(gemini-2.5-pro
                    gemini-2.5-flash)))

  (let ((gemini-key (getenv "GEMINI_API_KEY")))
    (if (and gemini-key (not (string-empty-p gemini-key)))
        (setq gptel-backend my/gptel-gemini
              gptel-model 'gemini-2.5-pro)
      (setq gptel-backend my/gptel-ollama
            gptel-model 'gemma4:e4b))))

;;; llms.el ends here
