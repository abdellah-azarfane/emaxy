;; init.el --- Emaxy Init -*- lexical-binding: t; -*-

;;Author
(setq user-full-name "Abdellah Azarfane"
      user-mail-address "abdellahazarfane@proton.me")

;;; Code:

(when (file-exists-p custom-file)
  (load custom-file :noerror :nomessage))

(emaxy-load-file "core/defaults.el")

(defun emaxy-load-modules (category)
  "Load every .el file in modules/CATEGORY, alphabetically."
  (let ((dir (expand-file-name (format "modules/%s/" category)
                               user-emacs-directory)))
    (when (file-directory-p dir)
      (dolist (file (sort (directory-files dir t "\\.el\\'") #'string<))
        (load file nil (not emaxy-debug))))))

(dolist (category '("ui" "dev" "tools" "org"))
  (emaxy-load-modules category))

;; Local variables:
;; byte-compile-warnings: (not obsolete free-vars)
;; End:
