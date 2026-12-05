;;; init-yasnippet.el --- Snippet support

;; Enable snippets globally; the bundled snippet set loads afterwards.
(use-package yasnippet
  :diminish yas-minor-mode
  :hook (after-init . yas-global-mode))

;; :after avoids loading the snippet collection before yasnippet is ready.
(use-package yasnippet-snippets
  :after yasnippet)

(provide 'init-yasnippet)
