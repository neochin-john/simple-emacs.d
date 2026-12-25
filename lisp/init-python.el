;;; init-python.el --- Python support

;; Copy PYTHONPATH from the login shell when exec-path-from-shell is active.
(use-package python
  :straight (:type built-in)
  :config
  (with-eval-after-load 'exec-path-from-shell
    (exec-path-from-shell-copy-env "PYTHONPATH")))

(use-package pyvenv
  :defer t
  :init
  ;; Activate a project venv lazily when a Python buffer is opened.
  (defun my/python/activate-project-venv ()
    "Find .venv upward from the current file and activate it."
    (pyvenv-mode 1)
    (when-let* ((root (locate-dominating-file default-directory ".venv")))
      (let ((venv (expand-file-name ".venv" root)))
        (when (file-directory-p venv)
          (setq-local pyvenv-activate venv)
          (unless (and pyvenv-virtual-env
                       (string= (expand-file-name pyvenv-virtual-env)
                                (expand-file-name venv)))
            (pyvenv-activate venv))))))
  (add-hook 'python-mode-hook #'my/python/activate-project-venv)
  (add-hook 'python-ts-mode-hook #'my/python/activate-project-venv))

;; Org Babel runs Python source blocks outside `python-mode', so the hooks
;; above never fire for them.  Reuse the same ".venv upward" convention and
;; point `org-babel-python-command' at the project venv per Org buffer.
(defvar org-babel-python-command)

(defun my/python/python-venv-executable (venv)
  "Return the Python executable inside VENV, or nil if none exists."
  (catch 'found
    (dolist (rel '("Scripts/python.exe" "bin/python.exe" "bin/python"))
      (let ((exe (expand-file-name rel venv)))
        (when (file-executable-p exe)
          (throw 'found exe))))))

(defun my/python/org-babel-set-python-venv ()
  "Use the nearest .venv's Python for Python blocks in this Org buffer."
  (when-let* ((root (locate-dominating-file default-directory ".venv"))
              (exe (my/python/python-venv-executable
                    (expand-file-name ".venv" root))))
    (setq-local org-babel-python-command exe)))

(add-hook 'org-mode-hook #'my/python/org-babel-set-python-venv)

(provide 'init-python)
