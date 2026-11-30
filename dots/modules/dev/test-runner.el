;;; test-runner.el --- Run and test projects across ML, systems, and Nix -*- lexical-binding: t; -*-

(require 'cl-lib)

(defvar my/test-runner-alist
  '((python-ts-mode
     :run            "python3 %f"
     :test-all       "python3 -m pytest"
     :test-file      "python3 -m pytest %f"
     :test-at-point  "python3 -m pytest %f::%t"
     :test-single    "python3 -m pytest %f::%t -x"
     :bench-all      "python3 -m pytest --benchmark-only"
     :bench-at-point "python3 -m pytest --benchmark-only -k %t")
    (rust-ts-mode
     :run            "cargo run"
     :test-all       "cargo test"
     :test-file      "cargo test"
     :test-at-point  "cargo test %t"
     :test-single    "cargo test %t -- --exact"
     :bench-all      "cargo bench"
     :bench-at-point "cargo bench %t")
    (c-ts-mode
     :run            "cmake --build build && ./build/main"
     :test-all       "ctest --test-dir build --output-on-failure")
    (c++-ts-mode
     :run            "cmake --build build && ./build/main"
     :test-all       "ctest --test-dir build --output-on-failure")
    (ess-r-mode
     :run            "Rscript %f"
     :test-all       "Rscript -e 'testthat::test_local()'"))
  "Alist of major-mode -> command plist.
Tokens: %f current file, %t test name at point, %d project root.")

(defvar my/test-name-extractors
  '((python-ts-mode . my/python-test-name-at-point)
    (rust-ts-mode   . my/rust-test-name-at-point))
  "Alist of major-mode -> function returning test name at point.")

(defun my/rust-test-name-at-point ()
  "Return Rust `#[test]` function name at or above point."
  (save-excursion
    (end-of-line)
    (when (re-search-backward
           "#\\[test\\]\\s-*\n\\s-*fn \\([A-Za-z0-9_]+\\)"
           nil t)
      (match-string-no-properties 1))))

(defun my/python-test-name-at-point ()
  "Return pytest `test_*` function name at or above point."
  (save-excursion
    (end-of-line)
    (when (re-search-backward
           "^\\s-*def \\(test_[A-Za-z0-9_]+\\)"
           nil t)
      (match-string-no-properties 1))))

(defun my/test--get-config (key)
  "Look up command KEY for current major mode or a parent mode."
  (let ((entry (or (alist-get major-mode my/test-runner-alist)
                   (cl-loop for (mode . plist) in my/test-runner-alist
                            when (derived-mode-p mode)
                            return plist))))
    (when entry (plist-get entry key))))

(defun my/test--name-at-point ()
  "Extract the test/benchmark name at point for the current mode."
  (let ((fn (alist-get major-mode my/test-name-extractors)))
    (when fn (funcall fn))))

(defun my/test--project-root ()
  "Return project root via `project.el`, falling back to `default-directory`."
  (if-let* ((proj (project-current)))
      (project-root proj)
    default-directory))

(defun my/test--resolve-cmd (cmd)
  "Replace `%f`, `%t`, and `%d` placeholders in CMD."
  (let* ((file  (or (buffer-file-name) ""))
         (root  (my/test--project-root))
         (tname (or (my/test--name-at-point) ""))
         (cmd   (string-replace "%f" file  cmd))
         (cmd   (string-replace "%t" tname cmd))
         (cmd   (string-replace "%d" root  cmd)))
    cmd))

(defun my/test--run (key)
  "Run command KEY in `compile` from the project root."
  (let ((cmd (my/test--get-config key)))
    (unless cmd
      (user-error "No %s command configured for %s" key major-mode))
    (let* ((resolved (my/test--resolve-cmd cmd))
           (final    (if current-prefix-arg
                         (read-string "Command: " resolved)
                       resolved))
           (default-directory (my/test--project-root)))
      (compile final))))

(defun my/run ()
  "Run project in Ghostel if available, falling back to `compile`."
  (interactive)
  (let ((cmd (my/test--get-config :run)))
    (unless cmd
      (user-error "No :run command configured for %s" major-mode))
    (let* ((resolved (my/test--resolve-cmd cmd))
           (final    (if current-prefix-arg
                         (read-string "Run: " resolved)
                       resolved))
           (root     (my/test--project-root)))
      (if (my/ghostel-available-p)
          (my/ghostel-run final root)
        (let ((default-directory root))
          (compile final))))))

(defun my/test-all ()
  "Run all tests for the current project/mode."
  (interactive)
  (my/test--run :test-all))

(defun my/test-file ()
  "Run tests for the current file."
  (interactive)
  (my/test--run :test-file))

(defun my/test-rerun ()
  "Re-run the last compilation/test command."
  (interactive)
  (recompile))

(defun my/bench-all ()
  "Run all benchmarks for the current project/mode."
  (interactive)
  (my/test--run :bench-all))

(defun my/test-at-point ()
  "Run the test under or immediately above point."
  (interactive)
  (unless (my/test--name-at-point)
    (user-error "No test found at point"))
  (my/test--run :test-at-point))

(defun my/test-single ()
  "Run the test at point and stop on first failure when supported."
  (interactive)
  (unless (my/test--name-at-point)
    (user-error "No test found at point"))
  (my/test--run :test-single))

(defun my/bench-at-point ()
  "Run the benchmark at point."
  (interactive)
  (unless (my/test--name-at-point)
    (user-error "No benchmark found at point"))
  (my/test--run :bench-at-point))

;;; test-runner.el ends here
