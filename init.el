;; Allow `require' to find the config modules under lisp/.
(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

;; Load order matters: constants, proxy and package setup come first.
;; Core setup and editing tools.
(require 'init-const)
(require 'init-proxy)
(require 'init-package)
(require 'init-basic)
(require 'init-edit)
(require 'init-ivy)
(require 'init-company)
(require 'init-yasnippet)
(require 'init-highlight)
(require 'init-window)
(require 'init-treemacs)
(require 'init-projectile)
(require 'init-magit)
(require 'init-flycheck)

;; Language support and major modes.
(require 'init-org)
(require 'init-markdown)
(require 'init-tex)
(require 'init-lsp)
(require 'init-c)
(require 'init-python)
(require 'init-web)
(require 'init-go)
(require 'init-rust)

;; Debug support.
(require 'init-dap)

;; AI helpers.
(require 'init-ai)

;; Load Custom settings last so they override module defaults.
(load custom-file t)
;; Ask for confirmation before killing Emacs.
(setq confirm-kill-emacs #'y-or-n-p)

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(lsp-ui-sideline-code-action ((t (:inherit warning))))
 '(whitespace-empty ((t (:extend t :background "gray11" :foreground "#ffdd33"))))
 '(whitespace-indentation ((t (:extend t :foreground "#404040"))))
 '(whitespace-space ((t (:extend t :foreground "#404040"))))
 '(whitespace-tab ((t (:extend t :foreground "#404040")))))
