;;; init-treemacs.el --- File tree sidebar

(use-package treemacs
  :bind (("M-0" . treemacs-select-window))
  :config
  ;; Follow the current projectile project when available.
  (use-package treemacs-projectile
    :after projectile))

(provide 'init-treemacs)
