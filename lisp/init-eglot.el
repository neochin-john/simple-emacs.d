;;; init-eglot.el --- Language server setup with Eglot

(defun my/eglot/eglot-ensure ()
  "Start Eglot in programming buffers except Lisp dialects."
  (unless (derived-mode-p 'emacs-lisp-mode 'lisp-mode)
    ;; use-package defers Eglot, so load it before calling in.
    (require 'eglot)
    (eglot-ensure)))

(defun my/eglot/disable-inlay-hints ()
  "Turn off inlay hints by default in Eglot-managed buffers.
Still allows `M-x eglot-inlay-hints-mode' to enable them per buffer."
  (eglot-inlay-hints-mode -1))

(defun my/eglot/toggle-auto-format ()
  "Toggle on-type formatting, i.e. formatting on RET and trigger characters."
  (interactive)
  ;; use-package defers Eglot, so load it before touching its variables.
  (require 'eglot)
  (if (memq :documentOnTypeFormattingProvider
            eglot-ignored-server-capabilities)
      (setq eglot-ignored-server-capabilities
            (delq :documentOnTypeFormattingProvider
                  eglot-ignored-server-capabilities))
    (add-to-list 'eglot-ignored-server-capabilities
                 :documentOnTypeFormattingProvider))
  (message "Eglot on-type formatting %s"
           (if (memq :documentOnTypeFormattingProvider
                     eglot-ignored-server-capabilities)
               "disabled" "enabled")))

(use-package eglot
  ;; Use built-in Eglot.  straight would otherwise install the ELPA copy,
  ;; whose `refactor' dependency was retired and now points at the deleted
  ;; https://github.com/emacsattic/refactor, hanging startup.
  :straight (:type built-in)
  :hook (prog-mode . my/eglot/eglot-ensure)
        (eglot-managed-mode . my/eglot/disable-inlay-hints)
  :init
  (setq read-process-output-max (* 1024 1024))
  :config
  ;; Keep the completion backends configured in init-company.el.
  (add-to-list 'eglot-stay-out-of 'company)
  ;; No automatic formatting on RET by default; toggle it with
  ;; `my/eglot/toggle-auto-format'.
  (add-to-list 'eglot-ignored-server-capabilities
               :documentOnTypeFormattingProvider)
  (let ((cargo-bin (expand-file-name ".cargo/bin"
                                     (or (getenv "USERPROFILE")
                                         (getenv "HOME")
                                         "~"))))
    ;; GUI Emacs on MSYS2 does not inherit the shell's Cargo bin.
    (when (and sys/win32p sys/msys2p)
      (add-to-list 'exec-path cargo-bin))
    (let* ((program (if sys/msys2p "neocmakelsp.exe" "neocmakelsp"))
           (cargo-exe (expand-file-name program cargo-bin))
           (server (and (or sys/msys2p sys/linuxp)
                        (or (executable-find program)
                            (when (file-executable-p cargo-exe) cargo-exe)))))
      ;; Prefer neocmakelsp over Eglot's default CMake server.
      (when server
        (add-to-list 'eglot-server-programs
                     `(cmake-mode . (,server "stdio")))))))

(use-package cmake-mode
  :mode ("CMakeLists\\.txt\\'" "\\.cmake\\'"))

(use-package cmake-font-lock
  :after cmake-mode
  :config (cmake-font-lock-activate))

(provide 'init-eglot)
