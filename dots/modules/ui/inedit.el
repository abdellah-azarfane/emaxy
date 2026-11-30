;;; modules/ui/editing.el --- Editing, indentation, fringes & formatting -*- lexical-binding: t; -*-

(setq global-text-scale-adjust-resizes-frames nil
      delete-pair-blink-delay 0.03
      tab-always-indent 'complete
      tab-first-completion 'word-or-paren-or-punct
      read-extended-command-predicate #'command-completion-default-include-p
      comment-multi-line t
      comment-empty-lines t
      sentence-end-double-space nil
      require-final-newline t
      lazy-highlight-initial-delay 0
      x-underline-at-descent-line t)

(setq-default display-line-numbers-width 3
              display-line-numbers-widen t
              left-fringe-width 8
              right-fringe-width 8
              indicate-buffer-boundaries nil
              indicate-empty-lines nil
              word-wrap t
              truncate-lines t
              truncate-partial-width-windows nil
              electric-indent-chars '(?\n ?\^?)
              indent-tabs-mode nil
              tab-width 4
              fill-column 80)

;;; modules/ui/editing.el ends here
