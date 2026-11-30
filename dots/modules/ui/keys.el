;;; modules/ui/keys.el --- Meow modal editing and global keybindings -*- lexical-binding: t; -*-

;; Global utility & prefix bindings (accessible via C-c ... or Meow Keypad SPC c ...)
(global-set-key (kbd "C-x C-b") #'ibuffer)
(global-set-key (kbd "C-c B")   #'switch-to-buffer)

;; Org & Agenda (C-c o ...)
(global-set-key (kbd "C-c o a") #'org-agenda)
(global-set-key (kbd "C-c o c") #'org-capture)
(global-set-key (kbd "C-c o d") #'my/org-agenda-dashboard)
(global-set-key (kbd "C-c o l") #'org-store-link)

;; Org-roam (C-c n ...)
(global-set-key (kbd "C-c n f") #'org-roam-node-find)
(global-set-key (kbd "C-c n i") #'org-roam-node-insert)
(global-set-key (kbd "C-c n t") #'org-roam-dailies-goto-today)
(global-set-key (kbd "C-c n b") #'org-roam-buffer-toggle)
(global-set-key (kbd "C-c n g") #'org-roam-ui-open)

;; Writing & Spelling toggles (C-c t ...)
(global-set-key (kbd "C-c t s") #'my/toggle-ispell-lang)
(global-set-key (kbd "C-c t z") #'my/zen-mode)

;; Test runner (C-c r ...)
(global-set-key (kbd "C-c r r") #'my/run)
(global-set-key (kbd "C-c r a") #'my/test-all)
(global-set-key (kbd "C-c r f") #'my/test-file)
(global-set-key (kbd "C-c r t") #'my/test-at-point)
(global-set-key (kbd "C-c r l") #'my/test-rerun)
(global-set-key (kbd "C-c r s") #'my/test-single)
(global-set-key (kbd "C-c r b") #'my/bench-all)
(global-set-key (kbd "C-c r B") #'my/bench-at-point)

;; Meow QWERTY setup
(defun emaxy/meow-setup ()
  "Configure Meow QWERTY keybindings."
  (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)

  ;; MOTION state (special modes like dired, help, magit)
  (meow-motion-define-key
   '("j" . meow-next)
   '("k" . meow-prev)
   '("<escape>" . ignore))

  ;; LEADER keybindings (accessed via SPC)
  (meow-leader-define-key
   ;; Execute original command shadowed in MOTION state
   '("j" . "H-j")
   '("k" . "H-k")
   ;; Digit arguments
   '("1" . meow-digit-argument)
   '("2" . meow-digit-argument)
   '("3" . meow-digit-argument)
   '("4" . meow-digit-argument)
   '("5" . meow-digit-argument)
   '("6" . meow-digit-argument)
   '("7" . meow-digit-argument)
   '("8" . meow-digit-argument)
   '("9" . meow-digit-argument)
   '("0" . meow-digit-argument)
   ;; Cheatsheet & help
   '("/" . meow-keypad-describe-key)
   '("?" . meow-cheatsheet))

  ;; NORMAL state
  (meow-normal-define-key
   '("0" . meow-expand-0)
   '("9" . meow-expand-9)
   '("8" . meow-expand-8)
   '("7" . meow-expand-7)
   '("6" . meow-expand-6)
   '("5" . meow-expand-5)
   '("4" . meow-expand-4)
   '("3" . meow-expand-3)
   '("2" . meow-expand-2)
   '("1" . meow-expand-1)
   '("-" . negative-argument)
   '(";" . meow-reverse)
   '("," . meow-inner-of-thing)
   '("." . meow-bounds-of-thing)
   '("[" . meow-beginning-of-thing)
   '("]" . meow-end-of-thing)
   '("a" . meow-append)
   '("A" . meow-open-below)
   '("b" . meow-back-word)
   '("B" . meow-back-symbol)
   '("c" . meow-change)
   '("d" . meow-delete)
   '("D" . meow-backward-delete)
   '("e" . meow-next-word)
   '("E" . meow-next-symbol)
   '("f" . meow-find)
   '("g" . meow-cancel-selection)
   '("G" . meow-grab)
   '("h" . meow-left)
   '("H" . meow-left-expand)
   '("i" . meow-insert)
   '("I" . meow-open-above)
   '("j" . meow-next)
   '("J" . meow-next-expand)
   '("k" . meow-prev)
   '("K" . meow-prev-expand)
   '("l" . meow-right)
   '("L" . meow-right-expand)
   '("m" . meow-join)
   '("n" . meow-search)
   '("o" . meow-block)
   '("O" . meow-to-block)
   '("p" . meow-yank)
   '("q" . meow-quit)
   '("Q" . meow-goto-line)
   '("r" . meow-replace)
   '("R" . meow-swap-grab)
   '("s" . meow-kill)
   '("t" . meow-till)
   '("u" . meow-undo)
   '("U" . meow-undo-in-selection)
   '("v" . meow-visit)
   '("w" . meow-mark-word)
   '("W" . meow-mark-symbol)
   '("x" . meow-line)
   '("X" . meow-goto-line)
   '("y" . meow-save)
   '("Y" . meow-sync-grab)
   '("z" . meow-pop-selection)
   '("'" . repeat)
   '("<escape>" . ignore)))

(use-package which-key
  :ensure nil
  :init (which-key-mode 1))

(setq select-enable-clipboard t
      select-enable-primary t
      save-interprogram-paste-before-kill t)

(use-package meow
  :ensure nil ; Installed via NixOS epkgs
  :demand t
  :config
  (emaxy/meow-setup)
  (meow-global-mode 1))

;;; modules/ui/keys.el ends here
