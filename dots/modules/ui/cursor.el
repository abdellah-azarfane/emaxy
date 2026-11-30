;;; modules/ui/cursor.el --- Cursor appearance & behavior -*- lexical-binding: t; -*-

(when (bound-and-true-p blink-cursor-mode)
  (blink-cursor-mode -1))

(setq blink-matching-paren nil
      x-stretch-cursor nil
      highlight-nonselected-windows nil)

(setq-default cursor-in-non-selected-windows nil)

;;; modules/ui/cursor.el ends here
