;;; modules/ui/fonts.el --- Faces & script fontsets -*- lexical-binding: t; -*-

(defun my/apply-fonts-and-scripts (&optional frame)
  "Configure base faces and script fallbacks for FRAME or current frame."
  (with-selected-frame (or frame (selected-frame))
    (when (display-graphic-p)
      (set-face-attribute 'default nil
                          :family "JetBrainsMono Nerd Font"
                          :height 110)
      (set-face-attribute 'variable-pitch nil
                          :family "Merriweather"
                          :height 120)
      (set-face-attribute 'fixed-pitch nil
                          :family "JetBrainsMono Nerd Font"
                          :height 110)
      (set-fontset-font t 'arabic
                        (font-spec :family "IBM Plex Sans Arabic" :size 14)
                        nil 'prepend)
      (set-fontset-font t 'mathematical
                        (font-spec :family "JuliaMono")
                        nil 'prepend))))

(use-package nerd-icons
  :ensure t
  :custom
  (nerd-icons-font-family "JetBrainsMono Nerd Font"))

(add-hook 'after-init-hook #'my/apply-fonts-and-scripts)
(add-hook 'server-after-make-frame-hook #'my/apply-fonts-and-scripts)

;;; modules/ui/fonts.el ends here
