;;; init-flycheck.el --- Syntax checking

(use-package flycheck
  ;; :hook (prog-mode . flycheck-mode)
  :config
  ;; Show the error list in a short bottom side window.
  (add-to-list 'display-buffer-alist
             `(,(rx bos "*Flycheck errors*" eos)
              (display-buffer-reuse-window
               display-buffer-in-side-window)
              (side            . bottom)
              (reusable-frames . visible)
              (window-height   . 0.15)))
  ;; Let Flycheck see the same load path as Emacs itself.
  (setq flycheck-emacs-lisp-load-path 'inherit))

(provide 'init-flycheck)
