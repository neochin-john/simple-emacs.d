;;; init-highlight.el --- Highlighting minor modes

;; Colorize color literals and TODO keywords in supported modes.
(use-package rainbow-mode
  :diminish
  :hook ((html-mode php-mode) . rainbow-mode))

;; Highlight TODO/FIXME keywords globally.
(use-package hl-todo
  :diminish
  :hook (after-init . global-hl-todo-mode))

(provide 'init-highlight)
