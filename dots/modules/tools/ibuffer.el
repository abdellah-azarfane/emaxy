;;; modules/tools/ibuffer.el --- Ibuffer list formatting -*- lexical-binding: t; -*-

(use-package ibuffer
  :ensure nil
  :commands (ibuffer)
  :custom
  (ibuffer-formats
   '((mark modified read-only locked
           " " (name 55 55 :left :elide)
           " " (size 8 -1 :right)
           " " (mode 18 18 :left :elide) " " filename-and-process)
     (mark " " (name 16 -1) " " filename))))

;;; modules/tools/ibuffer.el ends here
