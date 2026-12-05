;;; init-lsp.el --- Language server setup

(use-package lsp-mode
  :hook ((prog-mode
          . (lambda ()
              (unless (derived-mode-p 'emacs-lisp-mode 'lisp-mode)
                (lsp-deferred))))
         (lsp-mode . lsp-enable-which-key-integration))
  :init
  ;; @see https://github.com/emacs-lsp/lsp-mode#performance
  (setq read-process-output-max (* 1024 1024))
  (setq lsp-keymap-prefix "C-c l")
  :config
  ;; MSYS2 npm uses Unix-style bin/ layout even on Windows;
  ;; lsp-mode's lsp--npm-dependency-path omits "bin/" on windows-nt.
  (when (eq system-type 'windows-nt)
    (when sys/msys2p
      (add-to-list 'exec-path (concat (getenv "USERPROFILE") "/.cargo/bin")))
    (eval-after-load 'lsp-javascript
      (lambda ()
        (let ((npm-root (expand-file-name ".cache/lsp/npm" user-emacs-directory)))
          (lsp-dependency 'typescript-language-server
                          `(:system ,(concat npm-root "/typescript-language-server/bin/typescript-language-server")))
          (lsp-dependency 'typescript
                          `(:system ,(concat npm-root "/typescript/bin/tsserver"))))))))

(use-package lsp-ui
  :diminish
  :config
  (setq lsp-ui-doc-position 'top))

(use-package lsp-ivy
  :diminish
  :after lsp-mode)

(use-package lsp-treemacs
  :diminish
  :after lsp-mode
  :config
  ;; Workaround: `lsp-defun' expands (&optional ...) alongside destructuring into
  ;; extra mandatory INPUTn slots; callers pass 3 args → wrong-number-of-arguments.
  ;; See emacs-lsp/lsp-protocol `lsp-defun' vs lsp-treemacs call hierarchy ret-action.
  (defun lsp-treemacs--call-hierarchy-ret-action (item &optional callsite-start callsite-uri)
    "Build the ret action for a call hierarchy item.
Prefer CALLSITE-START and CALLSITE-URI when provided."
    (-let (((&CallHierarchyItem :uri :selection-range (&Range :start)) item))
      (let ((target-uri (or callsite-uri uri))
            (target-start (or callsite-start start)))
        (lsp-treemacs--open-file-in-mru (lsp--uri-to-path target-uri))
        (goto-char (lsp--position-to-point target-start))
        (run-hooks 'xref-after-jump-hook)))))

;; Debug tools are loaded only when F5 or dap commands are used.
(use-package dap-mode
  :diminish
  :defer t
  :commands (dap-mode dap-hydra)
  :bind ("<f5>" . my/dap-toggle)
  :init
  (defun my/dap-toggle ()
    "Toggle dap-mode on demand, keeping debug tools out of startup."
    (interactive)
    (if dap-mode
        (dap-mode -1)
      (dap-mode 1)
      (when (fboundp 'dap-hydra)
        (dap-hydra))))
  :hook (dap-mode . dap-ui-mode))

(use-package cmake-mode
  :mode ("CMakeLists\\.txt\\'" "\\.cmake\\'")
  :hook (cmake-mode . lsp-deferred)
  :init
  (let* ((cargo-bin (if sys/msys2p
                        (expand-file-name ".cargo/bin"
                                          (or (getenv "USERPROFILE")
                                              (getenv "HOME")
                                              "~"))
                      (expand-file-name "~/.cargo/bin")))
         (program (if sys/msys2p "neocmakelsp.exe" "neocmakelsp"))
         (cargo-exe (expand-file-name program cargo-bin))
         (server (and (or sys/msys2p sys/linuxp)
                      (or (executable-find program)
                          (when (file-executable-p cargo-exe) cargo-exe)))))
    (when server
      (setq lsp-cmake-server-command (list server "stdio")))))

(use-package cmake-font-lock
  :after cmake-mode
  :config (cmake-font-lock-activate))

(provide 'init-lsp)
