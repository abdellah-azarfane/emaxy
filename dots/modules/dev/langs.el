;;; modules/dev/langs.el --- Language indentation and SQL/MySQL settings -*- lexical-binding: t; -*-

;; Language-specific indentation
(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 80
              js-indent-level 2
              css-indent-offset 2)(with-eval-after-load 'web-mode

  (setq web-mode-markup-indent-offset 2
        web-mode-css-indent-offset 2
        web-mode-code-indent-offset 2))

(with-eval-after-load 'python
  (setq python-indent-offset 4
        python-shell-interpreter "python3"))

;; SQL (MySQL & PostgreSQL)
(with-eval-after-load 'sql
  (setq sql-product 'postgres
        sql-mysql-options '("-C" "-t" "-f" "-n")
        sql-connection-alist
        '((local-postgres
           (sql-product 'postgres)
           (sql-server "127.0.0.1")
           (sql-user "postgres")
           (sql-port 5432))
          (local-mysql
           (sql-product 'mysql)
           (sql-server "127.0.0.1")
           (sql-user "root")
           (sql-port 3306))))

  (add-hook 'sql-interactive-mode-hook
            (lambda ()
              (setq-local truncate-lines t))))

(use-package sql-indent
  :ensure t
  :hook (sql-mode . sqlind-minor-mode))

;;; moduels/dev/langs.el ends here
