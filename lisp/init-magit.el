;;; init-magit.el --- Git interface

;; Magit for Git; smerge-mode handles conflict markers in visited files.
(use-package magit)
(use-package smerge-mode
  :straight (:type built-in))

(provide 'init-magit)
