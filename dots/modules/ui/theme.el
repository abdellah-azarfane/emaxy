;;; modules/ui/theme.el --- theme -*- lexical-binding: t; -*-

(use-package transient :ensure t)

(defvar my/theme-list
  '(ember        ;; local custom theme in themes/
    ember-light
    doom-zenburn
    doom-oceanic-next
    doom-feather-dark
    doom-rouge
    doom-gruvbox)
  "Themes available for cycling/selection.")

(defvar my/theme-save-file
  (expand-file-name "my-last-theme.el" user-emacs-directory)
  "File used to persist the last chosen theme between sessions.")

(defvar my/current-theme 'ember
  "Theme loaded at startup; overridden by `my/theme-save-file' if present.")

(defun my/load-theme (theme)
  "Disable current themes and load THEME, then remember the choice."
  (interactive
   (list (intern (completing-read "Theme: " my/theme-list))))
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme theme t)
  (setq my/current-theme theme)
  (with-temp-file my/theme-save-file
    (insert ";; -*- lexical-binding: t; -*-\n")
    (prin1 `(setq my/current-theme ',theme) (current-buffer))
    (insert "\n"))
  (message "Theme set to %s" theme))

(defun my/cycle-theme ()
  "Cycle to the next theme in `my/theme-list'."
  (interactive)
  (let* ((current (or (car custom-enabled-themes) (car my/theme-list)))
         (pos (or (cl-position current my/theme-list) -1))
         (next (nth (mod (1+ pos) (length my/theme-list)) my/theme-list)))
    (my/load-theme next)))

(use-package doom-themes
  :ensure t
  :demand t
  :config
  (if (file-exists-p my/theme-save-file)
      (load my/theme-save-file)
    (setq my/current-theme 'ember))
  (load-theme my/current-theme t))

;; Keybindings: pick a theme, or cycle through the list
(global-set-key (kbd "C-c t t") #'my/load-theme)
(global-set-key (kbd "C-c t c") #'my/cycle-theme)

;;; modules/ui/theme.el ends here
