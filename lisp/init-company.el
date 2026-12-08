;;; init-company.el --- Company completion setup

;; Eglot and a few local sources cover all completion needs; see below.
(use-package company
  :diminish
  :hook (after-init . global-company-mode)
  :init
  ;; Trimmed-down backends: Eglot goes through company-capf; only these few are needed otherwise.
  ;; The defaults (bbdb/semantic/gtags/etags/clang/cmake/nxml/css/oddmuse) are unused,
  ;; and keeping them makes startup require each one, wasting tens of milliseconds.
  (setq company-backends
        '(company-capf company-files company-keywords
          company-dabbrev-code company-dabbrev))
  ;; UI add-ons: icons, quick help, and history-based sorting.
  (use-package company-box
    :diminish
    :hook (company-mode . company-box-mode))
  (use-package company-quickhelp
    :hook (global-company-mode . company-quickhelp-mode))
  (use-package company-prescient
    :hook (global-company-mode . company-prescient-mode)))

(provide 'init-company)
