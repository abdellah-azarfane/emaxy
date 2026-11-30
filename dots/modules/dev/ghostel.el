;;; modules/dev/ghostel.el --- Ghostel terminal integration -*- lexical-binding: t; -*-

(use-package ghostel
  :ensure t)

(defun my/ghostel-available-p ()
  "Return non-nil if the `ghostel' package is loaded and ready."
  (fboundp 'ghostel))

(defun my/ghostel-run (command &optional directory)
  "Run COMMAND in a new Ghostel terminal buffer, shown in another window.
DIRECTORY, if given, becomes the terminal's starting directory."
  (let* ((default-directory (or directory default-directory))
         (buf-name (generate-new-buffer-name "*ghostel-run*"))
         (ghostel-buffer-name buf-name))
    (save-selected-window
      (ghostel))
    (switch-to-buffer-other-window buf-name)
    (with-current-buffer buf-name
      (ghostel-send-string (concat command "\n")))))

;;; modules/dev/ghostel.el ends here
