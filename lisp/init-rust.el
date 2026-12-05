;;; init-rust.el --- Rust support

;; Keep rust-mode independent of treesitter-derived modes.
(use-package rust-mode
  :init
  (setq rust-mode-treesitter-derive nil))

;; Major mode for RON (Rusty Object Notation), a serde-friendly data format.
(use-package ron-mode
  :mode ("\\.ron" . ron-mode))

(provide 'init-rust)
