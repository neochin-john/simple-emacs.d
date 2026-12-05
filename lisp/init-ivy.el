;;; init-ivy.el --- Ivy completion setup

;; Counsel integrates Ivy into common commands; fzf speeds up file lookup.
(use-package counsel
  :diminish ivy-mode counsel-mode
  :hook ((after-init . ivy-mode)
         (ivy-mode . counsel-mode))
  :config
  (setq counsel-fzf-cmd "fd --exclude .git --exclude node_modules --color never '%s'"))
  
;; Sort candidates by recency and persist the scores across sessions.
(use-package ivy-prescient
  :diminish
  :hook ((ivy-mode . ivy-prescient-mode)
         (ivy-prescient-mode . prescient-persist-mode))
  :init
  (setq prescient-filter-method '(literal regexp initialism))
  (with-eval-after-load 'counsel
    (setf (alist-get 'counsel-rg ivy-re-builders-alist) #'ivy--regex-plus)))

;; Use the symbol at point as the initial input for project-wide search.
(use-package counsel-projectile
  :hook (counsel-mode . counsel-projectile-mode)
  :init (setq counsel-projectile-grep-initial-input '(ivy-thing-at-point)))

;; Browse and insert yasnippet templates through Ivy completion.
(use-package ivy-yasnippet
  :bind ("C-c C-y" . ivy-yasnippet))

;; Jump to visible text anywhere on screen via short character labels.
(use-package avy)

(provide 'init-ivy)
