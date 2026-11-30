;;; modules/ui/dashboard.el --- Startup dashboard configuration -*- lexical-binding: t; -*-

;;; Code:

(use-package dashboard
  :elpaca t
  :demand t
  :init
  (setq dashboard-startup-banner 'official ; or path to an image/text file
        dashboard-banner-logo-title "Welcome To Emaxy"
        dashboard-center-content t
        dashboard-vertically-center-content t
        dashboard-icon-type 'nerd-icons
        dashboard-display-icons-p t
        dashboard-set-heading-icons t
        dashboard-set-file-icons t
        dashboard-projects-backend 'project-el
        dashboard-items '((recents   . 5)
                          (bookmarks . 5)
                          (projects  . 5)
                          (agenda    . 5)))
  :config
  (dashboard-setup-startup-hook)
  (add-hook 'elpaca-after-init-hook #'dashboard-initialize))

;;; modules/ui/dashboard.el ends here
