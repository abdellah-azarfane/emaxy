;;; modules/tools/files.el --- File opening, symlinks, splits & uniquify -*- lexical-binding: t; -*-

(setq delete-by-moving-to-trash (not noninteractive)
      remote-file-name-inhibit-delete-by-moving-to-trash t
      find-file-suppress-same-file-warnings t
      find-file-visit-truename t
      vc-follow-symlinks t
      split-width-threshold 170
      split-height-threshold nil)

(use-package uniquify
  :ensure nil
  :custom
  (uniquify-buffer-name-style 'forward))

;;; modules/tools/files.el ends here
