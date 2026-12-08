;;; init-package.el --- Package system setup

;; straight.el is bootstrapped in early-init.el

;; Detect source changes on save instead of running find(1) at startup.
;; This skips the ~100-500ms startup scan for our 80+ packages.  Changes made
;; outside Emacs (e.g. `git pull') are not caught; in that case run
;; M-x straight-check-all.  Must be set before the first straight-use-package
;; call below, which is when the startup scan would otherwise be triggered.
(setq straight-check-for-modifications '(check-on-save))

;; Emacs 31.1 ships bind-key.  Register the built-in copy before use-package
;; is installed, otherwise straight pulls bind-key as its ELPA dependency.
(straight-use-package '(bind-key :type built-in))

(straight-use-package 'use-package)
(require 'use-package)

;; Install missing packages via straight and defer use-package declarations
;; by default so they only load when their commands or modes are needed.
(setq straight-use-package-by-default t
      use-package-always-defer t
      use-package-expand-minimally t
      use-package-enable-imenu-support t)

;; === Startup performance benchmarking ===
;; Normally commented out; uncomment the whole use-package block below
;; to run it.
;; (use-package benchmark-init
;;   :commands (benchmark-init/activate)
;;   :hook (after-init . benchmark-init/deactivate)
;;   :init (benchmark-init/activate))

(provide 'init-package)
