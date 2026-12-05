;;; init-dap.el --- Debug Adapter Protocol setup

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
  :hook (dap-mode . dap-ui-mode)
  :config
  ;; `dap-mode' is only the DAP client core; it needs a language adapter before
  ;; `dap-debug' can launch anything.  Load adapters for the languages configured
  ;; in this setup: C/C++, Rust, Python, Go and JavaScript/TypeScript (Node).
  (setq dap-python-debugger 'debugpy)
  (require 'dap-gdb)      ; C/C++ and Rust (GDB >= 14 speaks DAP natively)
  (require 'dap-python)   ; Python (needs `pip install debugpy')
  (require 'dap-dlv-go)   ; Go (needs `dlv' on PATH)
  (require 'dap-node)     ; JS/TS (first run: `M-x dap-node-setup')

  ;; Each template defaults to the file/binary next to the current buffer.
  ;; Use `dap-debug-edit-template' (hydra "de") to adjust it per project.
  (dap-register-debug-template "GDB::Current File"
    (list :type "gdb"
          :request "launch"
          :name "GDB::Current File"
          :program "${fileDirname}${fileBasenameNoExtension}"
          :cwd "${fileDirname}"))

  ;; Rust uses rust-gdb so standard types get pretty-printed.  Cargo projects
  ;; put binaries in target/debug/<crate>; change :program if needed.
  (dap-register-debug-template "Rust::Current File"
    (list :type "gdb"
          :request "launch"
          :name "Rust::Current File"
          :dap-server-path '("rust-gdb" "-i" "dap")
          :program "${fileDirname}${fileBasenameNoExtension}"
          :cwd "${fileDirname}"))

  (dap-register-debug-template "Python::Current File"
    (list :type "python"
          :request "launch"
          :name "Python::Current File"
          :program "${file}"
          :cwd "${fileDirname}"
          :args ""))

  (dap-register-debug-template "Go::Current File"
    (list :type "go"
          :request "launch"
          :name "Go::Current File"
          :mode "debug"
          :program "${fileDirname}"
          :args nil
          :env nil))

  (dap-register-debug-template "Node::Current File"
    (list :type "node"
          :request "launch"
          :name "Node::Current File"
          :program "${file}"
          :cwd "${fileDirname}")))

(provide 'init-dap)
;;; init-dap.el ends here
