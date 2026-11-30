;;; org-mode-config.el --- Org-mode workflow, agenda, capture, and babel -*- lexical-binding: t; -*-

(require 'cl-lib)

(setq org-directory "~/documents/org"
      org-modules '(org-habit)
      org-clock-out-when-done nil
      org-log-done 'time
      org-src-content-indentation 0
      org-src-fontify-natively t
      org-hide-leading-stars t
      org-return-follows-link t
      org-startup-folded 'showeverything
      org-cycle-emulate-tab t
      org-todo-keywords
      '((sequence "TODO(t)" "STRT(s)" "WAIT(w)" "HOLD(h)" "|" "DONE(d)" "KILL(k)")))

(defun my/org-get-todo-keywords-for (&optional keyword)
  "Return remaining sequence TODO keywords after KEYWORD."
  (when keyword
    (cl-loop for (type . keywords) in org-todo-keywords
             if (string= type "sequence")
             return (let ((kws (mapcar (lambda (k) (car (split-string k "(")))
                                       keywords)))
                      (cdr (member keyword kws))))))

(defun my/org--toggle-inline-images-in-subtree (&optional beg end)
  "Toggle inline images in region or subtree from BEG to END."
  (let ((overlays (overlays-in (or beg (point-min)) (or end (point-max)))))
    (if (cl-find-if (lambda (o) (overlay-get o 'org-image-overlay)) overlays)
        (org-remove-inline-images)
      (org-display-inline-images nil t beg end))))

(defun my/org/dwim-at-point (&optional arg)
  "Perform context-aware action at point in Org buffers."
  (interactive "P")
  (if (button-at (point))
      (call-interactively #'push-button)
    (let* ((context (org-element-context))
           (type (org-element-type context)))
      (while (and context (memq type '(verbatim code bold italic underline strike-through subscript superscript)))
        (setq context (org-element-property :parent context)
              type (org-element-type context)))
      (pcase type
        ((or `citation `citation-reference)
         (org-cite-follow context arg))

        (`headline
         (cond ((memq (bound-and-true-p org-goto-map) (current-active-maps))
                (org-goto-ret))
               ((and (fboundp 'toc-org-insert-toc) (member "TOC" (org-get-tags)))
                (toc-org-insert-toc)
                (message "Updating table of contents"))
               ((string= "ARCHIVE" (car-safe (org-get-tags)))
                (org-force-cycle-archived))
               ((or (org-element-property :todo-type context)
                    (org-element-property :scheduled context))
                (org-todo
                 (if (eq (org-element-property :todo-type context) 'done)
                     (or (car (my/org-get-todo-keywords-for (org-element-property :todo-keyword context)))
                         'todo)
                   'done))))
         (org-update-checkbox-count)
         (org-update-parent-todo-statistics)
         (let* ((beg (if (org-before-first-heading-p)
                         (line-beginning-position)
                       (save-excursion (org-back-to-heading) (point))))
                (end (if (org-before-first-heading-p)
                         (line-end-position)
                       (save-excursion (org-end-of-subtree) (point))))
                (overlays (ignore-errors (overlays-in beg end)))
                (latex-overlays
                 (cl-find-if (lambda (o) (eq (overlay-get o 'org-overlay-type) 'org-latex-overlay)) overlays))
                (image-overlays
                 (cl-find-if (lambda (o) (overlay-get o 'org-image-overlay)) overlays)))
           (my/org--toggle-inline-images-in-subtree beg end)
           (if (or image-overlays latex-overlays)
               (org-latex-preview-clear-overlays beg end)
             (org--latex-preview-region beg end))))

        (`clock (org-clock-update-time-maybe))

        (`footnote-reference
         (org-footnote-goto-definition (org-element-property :label context)))

        (`footnote-definition
         (org-footnote-goto-previous-reference (org-element-property :label context)))

        ((or `planning `timestamp)
         (org-follow-timestamp-link))

        ((or `table `table-row)
         (if (org-at-TBLFM-p)
             (org-table-calc-current-TBLFM)
           (ignore-errors
             (save-excursion
               (goto-char (org-element-property :contents-begin context))
               (org-call-with-arg 'org-table-recalculate (or arg t))))))

        (`table-cell
         (org-table-blank-field)
         (org-table-recalculate arg))

        (`babel-call
         (org-babel-lob-execute-maybe))

        (`statistics-cookie
         (save-excursion (org-update-statistics-cookies arg)))

        ((or `src-block `inline-src-block)
         (org-babel-execute-src-block arg))

        ((or `latex-fragment `latex-environment)
         (org-latex-preview arg))

        (`link
         (let* ((lineage (org-element-lineage context '(link) t))
                (path (org-element-property :path lineage)))
           (if (or (equal (org-element-property :type lineage) "img")
                   (and path (image-type-from-file-name path)))
               (my/org--toggle-inline-images-in-subtree
                (org-element-property :begin lineage)
                (org-element-property :end lineage))
             (org-open-at-point arg))))

        ((guard (org-element-property :checkbox (org-element-lineage context '(item) t)))
         (org-toggle-checkbox))

        (`paragraph
         (my/org--toggle-inline-images-in-subtree))

        (_
         (if (or (org-in-regexp org-ts-regexp-both nil t)
                 (org-in-regexp org-tsr-regexp-both nil t)
                 (org-in-regexp org-link-any-re nil t))
             (call-interactively #'org-open-at-point)
           (my/org--toggle-inline-images-in-subtree
            (org-element-property :begin context)
            (org-element-property :end context))))))))

(defun my/org--insert-item (direction)
  "Insert a new heading, table row, or list item ABOVE or BELOW point."
  (let ((context (org-element-lineage
                  (org-element-context)
                  '(table table-row headline inlinetask item plain-list)
                  t)))
    (pcase (org-element-type context)
      ((or `item `plain-list)
       (let ((orig-point (point)))
         (if (eq direction 'above)
             (org-beginning-of-item)
           (end-of-line))
         (let* ((ctx-item? (eq 'item (org-element-type context)))
                (ctx-cb (org-element-property :contents-begin context))
                (beginning-of-list? (and (not ctx-item?)
                                         (= ctx-cb orig-point)))
                (item-context (if beginning-of-list?
                                  (org-element-context)
                                context))
                (ictx-cb (org-element-property :contents-begin item-context))
                (empty? (and (eq direction 'below)
                             (or (not ictx-cb)
                                 (= ictx-cb (1+ (point))))))
                (pre-insert-point (point)))
           (when empty? (insert "x"))
           (org-insert-item (org-element-property :checkbox context))
           (when empty?
             (delete-region pre-insert-point (1+ pre-insert-point))))))
      ((or `table `table-row)
       (pcase direction
         ('below (save-excursion (org-table-insert-row t))
                 (org-table-next-row))
         ('above (save-excursion (org-shiftmetadown))
                 (org-table-previous-row))))
      (_
       (let ((level (or (org-current-level) 1)))
         (pcase direction
           (`below
            (let (org-insert-heading-respect-content)
              (goto-char (line-end-position))
              (org-end-of-subtree)
              (insert "\n" (make-string level ?*) " ")))
           (`above
            (org-back-to-heading)
            (insert (make-string level ?*) " ")
            (save-excursion (insert "\n"))))
         (run-hooks 'org-insert-heading-hook)
         (when-let* ((todo-keyword (org-element-property :todo-keyword context))
                     (todo-type    (org-element-property :todo-type context)))
           (org-todo
            (cond ((eq todo-type 'done)
                   (or (car (my/org-get-todo-keywords-for todo-keyword))
                       'todo))
                  (todo-keyword)
                  ('todo)))))))
    (when (org-invisible-p)
      (org-show-hidden-entry))))

(defun my/org/insert-item-below (count)
  "Insert COUNT new headings, table rows, or list items below point."
  (interactive "p")
  (dotimes (_ count) (my/org--insert-item 'below)))

(defun my/org/insert-item-above (count)
  "Insert COUNT new headings, table rows, or list items above point."
  (interactive "p")
  (dotimes (_ count) (my/org--insert-item 'above)))

(defun my/org/smart-return ()
  "Run `my/org/dwim-at-point' on checkboxes/TODOs, otherwise `org-return'."
  (interactive)
  (if (or (org-in-regexp "\\[[ X-]\\]")
          (and (org-at-heading-p) (org-in-regexp org-todo-regexp)))
      (my/org/dwim-at-point)
    (org-return)))

(defun my/org-insert-image ()
  "Select an image file and insert an Org link with inline preview."
  (interactive)
  (let ((selected-file (read-file-name "Select image: " "~/documents/pictures/" nil t)))
    (when selected-file
      (insert (format "[[file:%s]]\n" selected-file))
      (org-display-inline-images))))

(defun my/org-clock-in-if-starting ()
  "Clock in automatically when task state changes to STRT."
  (when (and (string= org-state "STRT")
             (not (org-clock-is-active)))
    (org-clock-in)))

(defun my/org-clock-out-if-not-starting ()
  "Clock out automatically when leaving STRT state."
  (when (and (org-clock-is-active)
             (not (string= org-state "STRT")))
    (org-clock-out)))

(add-hook 'org-after-todo-state-change-hook #'my/org-clock-in-if-starting)
(add-hook 'org-after-todo-state-change-hook #'my/org-clock-out-if-not-starting)
(add-hook 'org-mode-hook #'org-indent-mode)
(add-hook 'org-mode-hook #'display-line-numbers-mode)

(with-eval-after-load 'org
  (require 'org-tempo)
  (define-key org-mode-map (kbd "RET") #'my/org/smart-return)
  (define-key org-mode-map (kbd "<M-left>")  #'org-do-promote)
  (define-key org-mode-map (kbd "<M-right>") #'org-do-demote)
  (define-key org-mode-map (kbd "C-c C-i") #'my/org-insert-image)
  (define-key org-mode-map (kbd "C-c e")   #'org-set-effort)
  (define-key org-mode-map (kbd "C-c i")   #'org-clock-in)
  (define-key org-mode-map (kbd "C-c k") #'org-clock-out)
  (define-key org-mode-map (kbd "M-RET")        #'my/org/insert-item-below)
  (define-key org-mode-map (kbd "C-S-<return>") #'my/org/insert-item-above)
  (define-key org-mode-map (kbd "C-<return>")   #'my/org/dwim-at-point)

  (let ((map org-read-date-minibuffer-local-map))
    (keymap-set map "<left>"
                (lambda () (interactive) (org-eval-in-calendar '(calendar-backward-day 1))))
    (keymap-set map "<right>"
                (lambda () (interactive) (org-eval-in-calendar '(calendar-forward-day 1))))
    (keymap-set map "<up>"
                (lambda () (interactive) (org-eval-in-calendar '(calendar-backward-week 1))))
    (keymap-set map "<down>"
                (lambda () (interactive) (org-eval-in-calendar '(calendar-forward-week 1)))))

  ;; Modern Org capture templates
  (setq org-capture-templates
        '(("t" "Task" entry
           (file+headline "~/documents/org/inbox.org" "Inbox")
           "* TODO %^{Title}\n:PROPERTIES:\n:CREATED: %U\n:END:\n%?"
           :empty-lines 1)

          ("s" "Scheduled Event" entry
           (file+headline "~/documents/org/calendar.org" "Events")
           "* %^{Event}\nSCHEDULED: %^T\n:PROPERTIES:\n:CREATED: %U\n:END:\n%?"
           :empty-lines 1)

          ("d" "Deadline" entry
           (file+headline "~/documents/org/calendar.org" "Deadlines")
           "* TODO %^{Task}\nDEADLINE: %^d\n:PROPERTIES:\n:CREATED: %U\n:END:\n%?"
           :empty-lines 1)

          ("n" "Quick Note" entry
           (file+headline "~/documents/org/notes.org" "Notes")
           "* %^{Title} :note:\n:PROPERTIES:\n:CREATED: %U\n:END:\n%?"
           :prepend t
           :empty-lines 1)))

  (add-to-list 'org-structure-template-alist '("el" . "src emacs-lisp"))
  (add-to-list 'org-structure-template-alist '("py" . "src python"))
  (add-to-list 'org-structure-template-alist '("rs" . "src rust"))
  (add-to-list 'org-structure-template-alist '("cpp" . "src cpp"))
  (add-to-list 'org-structure-template-alist '("c"  . "src C"))
  (add-to-list 'org-structure-template-alist '("sh" . "src bash"))
  (add-to-list 'org-structure-template-alist '("nix" . "src nix"))
  (add-to-list 'org-structure-template-alist '("pu" . "src plantuml :file diagram.png"))
  (add-to-list 'org-src-lang-modes '("plantuml" . plantuml)))

(use-package org-auto-tangle
  :ensure t
  :defer t
  :hook (org-mode . org-auto-tangle-mode)
  :config
  (setq org-auto-tangle-default t))

(use-package org-appear
  :ensure t
  :defer t
  :hook (org-mode . org-appear-mode)
  :config
  (setq org-appear-autolinks t
        org-appear-autosubmarkers t))

(use-package org-modern
  :ensure t
  :hook (org-mode . org-modern-mode)
  :config
  (setq org-modern-star '("●" "○" "◆" "◇" "▸")
        org-modern-todo t
        org-modern-progress t
        org-modern-priority t
        org-modern-tag t
        org-modern-hide-stars t
        org-modern-block-fringe t
        org-modern-todo-faces
        '(("TODO" . (:background "#b8c4b8" :foreground "#1a1d21"))
          ("STRT" . (:background "#b4bcc4" :foreground "#1a1d21"))
          ("WAIT" . (:background "#d4ccb4" :foreground "#1a1d21"))
          ("HOLD" . (:background "#d4ccb4" :foreground "#1a1d21"))
          ("DONE" . (:background "#3d424a" :foreground "#8b919a"))
          ("KILL" . (:background "#3d424a" :foreground "#8b919a" :strike-through t)))))

(setq org-agenda-time-grid
      '((daily today require-timed)
        (500 600 700 800 900 1000 1100 1200
             1300 1400 1500 1600 1700 1800 1900 2000 2100)
        "      " "                ")
      org-agenda-current-time-string
      "    NOW                                         "
      org-habit-show-habits-only-for-today t
      org-habit-graph-column 50
      org-agenda-remove-tags t
      org-agenda-block-separator ?
      org-agenda-custom-commands
      '(("d" "Dashboard"
         ((tags "PRIORITY=\"A\""
                ((org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                 (org-agenda-overriding-header "\n  HIGHEST PRIORITY\n")
                 (org-agenda-prefix-format "  %?-12t %s")))
          (agenda ""
                  ((org-agenda-start-day "+0d")
                   (org-agenda-span 1)
                   (org-agenda-remove-tags t)
                   (org-agenda-todo-keyword-format "")
                   (org-agenda-scheduled-leaders '("" ""))
                   (org-agenda-overriding-header "\n  TODAY\n")
                   (org-agenda-prefix-format "  %?-12t %s")))
          (tags-todo "-STYLE=\"habit\""
                     ((org-agenda-overriding-header "\n  ALL TASKS\n")
                      (org-agenda-sorting-strategy '(priority-down))
                      (org-agenda-remove-tags t)
                      (org-agenda-prefix-format "  %?-12t %s"))))))
      org-refile-targets '((org-agenda-files :maxlevel . 4))
      org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil)

(defun my/org-agenda-dashboard ()
  "Open the custom org-agenda dashboard in a single window."
  (interactive)
  (org-agenda nil "d")
  (delete-other-windows))

(defvar my/babel-lang-features
  '(("C" . C) ("cpp" . C) ("C++" . C)
    ("sh" . shell) ("bash" . shell) ("zsh" . shell)
    ("elisp" . emacs-lisp))
  "Block languages whose `ob-' feature name differs from the block language.")

(defun my/babel-load-lang (&optional _arg info &rest _)
  "Load the `ob-' library for the source block about to execute."
  (let* ((lang (car (or info (org-babel-get-src-block-info t))))
         (feat (intern (format "ob-%s"
                               (or (cdr (assoc lang my/babel-lang-features))
                                   lang)))))
    (unless (or (fboundp (intern (concat "org-babel-execute:" lang)))
                (not (locate-library (symbol-name feat))))
      (require feat))))

(with-eval-after-load 'ob-core
  (advice-add 'org-babel-execute-src-block :before #'my/babel-load-lang))

(defvar my/org-src-lsp-extensions
  '((python-ts-mode    . "py")
    (rust-ts-mode      . "rs")
    (c-ts-mode         . "c")
    (c++-ts-mode       . "cpp")
    (js-ts-mode        . "js")
    (typescript-ts-mode . "ts")
    (tsx-ts-mode       . "tsx")
    (css-ts-mode       . "css")
    (html-ts-mode      . "html")
    (nix-ts-mode       . "nix"))
  "Major mode to file extension for giving `org-src' buffers a file URI for Eglot.")

(defun my/org-src-attach-file ()
  "Give an `org-src' buffer a temporary backing file so Eglot can attach."
  (when-let* ((ext (alist-get major-mode my/org-src-lsp-extensions))
              (dir (expand-file-name ".org-src-lsp/" default-directory))
              (file (expand-file-name
                     (format "%s.%s" (md5 (buffer-name)) ext) dir)))
    (make-directory dir t)
    (write-region (point-min) (point-max) file nil 'silent)
    (setq buffer-file-name file
          buffer-file-truename file)
    (set-buffer-modified-p nil)
    (eglot-ensure)))

(add-hook 'org-src-mode-hook #'my/org-src-attach-file)

(defun my/eglot-format-on-save ()
  "Format the current buffer via Eglot if managed, ignoring parse errors."
  (when (bound-and-true-p eglot--managed-mode)
    (condition-case err
        (eglot-format-buffer)
      (error (message "eglot format skipped: %s" (error-message-string err))))))

(defun my/org-src-format-before-exit ()
  "Format an `org-src' buffer via Eglot before exiting back to Org."
  (when (and (bound-and-true-p org-src-mode)
             (bound-and-true-p eglot--managed-mode))
    (my/eglot-format-on-save)))

(advice-add 'org-edit-src-exit :before #'my/org-src-format-before-exit)

(defun my/org-src-cleanup-lsp-file ()
  "Remove temporary Eglot backing file when an `org-src' buffer is killed."
  (when (and (bound-and-true-p org-src-mode)
             buffer-file-name
             (string-match-p "/\\.org-src-lsp/" buffer-file-name)
             (file-exists-p buffer-file-name))
    (delete-file buffer-file-name)))

(add-hook 'kill-buffer-hook #'my/org-src-cleanup-lsp-file)

(use-package plantuml-mode
  :ensure t
  :mode "\\.puml\\'"
  :custom
  (org-plantuml-exec-mode 'plantuml)
  (plantuml-default-exec-mode 'executable))

(use-package citar
  :ensure t
  :custom
  (org-cite-global-bibliography '("~/documents/academic/library/references.bib"))
  (citar-bibliography '("~/documents/academic/library/references.bib"))
  (citar-library-paths '("~/documents/academic/library/"))
  (citar-notes-paths '("~/documents/org/roam/"))
  (org-cite-insert-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-activate-processor 'citar)
  :bind
  (("C-c b c" . citar-insert-citation)
   ("C-c b o" . citar-open)))

(use-package citar-embark
  :ensure t
  :after (citar embark)
  :no-require
  :config (citar-embark-mode))

;;; org-mode-config.el ends here
