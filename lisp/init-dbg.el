;;; init-dbg.el --- Debug Adapter Protocol setup

;; Bright fringe arrow for the current dape stack frame; gruber-darker's
;; default fringe face is too dim.
(defface my/dbg/dape-arrow-face
  '((t :foreground "#ffdd33" :background "#3a3218"))
  "Face for dape's current-line fringe arrow.")

;; dape is a DAP client with built-in adapter configurations (gdb, lldb-dap,
;; debugpy, dlv, js-debug-*, ...).  It has no lsp-mode dependency and is
;; loaded on demand; <f5> starts a debugging session.
(use-package dape
  :commands (dape)
  :bind ("<f5>" . dape)
  :init
  (defun my/dbg/dape-cwd ()
    "Return the Projectile project root, or the current directory."
    (or (projectile-project-root) default-directory))
  (setq dape-cwd-function #'my/dbg/dape-cwd
        ;; Use the gdb-mi-like layout for the info/repl buffers.
        dape-buffer-window-arrangement 'gud)
  :config
  ;; At the `dape' prompt, any field can be overridden, e.g.
  ;; "gdb :program ./a.out :cwd ./build".  Built-in names include gdb,
  ;; lldb-dap, debugpy, dlv and js-debug-node.
  (when (file-exists-p dape-default-breakpoints-file)
    (dape-breakpoint-load))
  (add-hook 'kill-emacs-hook #'dape-breakpoint-save)

  ;; Make the stopped line and its fringe arrow stand out against the dark
  ;; gruber-darker theme.  dape uses `right-triangle' for the selected frame
  ;; and `hollow-right-triangle' for other frames.
  (set-face-attribute 'dape-source-line-face nil
                      :background "#303024"
                      :extend t)
  (when (and (window-system) (fboundp 'set-fringe-bitmap-face))
    (set-fringe-bitmap-face 'right-triangle 'my/dbg/dape-arrow-face)
    (set-fringe-bitmap-face 'hollow-right-triangle 'my/dbg/dape-arrow-face)))

;; Keep the gdb-like dape prefix usable with single-key repeats.
(use-package repeat
  :straight (:type built-in)
  :init
  (require 'repeat)
  (repeat-mode 1))

(provide 'init-dbg)
;;; init-dbg.el ends here
