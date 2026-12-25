;; === Startup performance profiling ===
;; Normally commented out; uncomment the next line to run the profiler.
;; (profiler-start 'cpu)

;; Disable GC during startup and restore it afterwards, so loading the
;; config is not interrupted by repeated garbage collections.
(defvar my/setting/gc-cons-threshold-backup gc-cons-threshold)
(defvar my/setting/gc-cons-percentage-backup gc-cons-percentage)
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

(defun my/setting/restore-gc-settings ()
  "Restore the startup GC settings once Emacs is idle."
  (setq gc-cons-threshold my/setting/gc-cons-threshold-backup
        gc-cons-percentage my/setting/gc-cons-percentage-backup))

(defun my/setting/after-init-setup ()
  "Schedule startup cleanup after the first frame is ready."
  ;; Startup performance profiling: use together with the
  ;; (profiler-start 'cpu) line above
  ;; (profiler-stop)
  ;; (profiler-report)
  ;; Delay by 1 second so startup is not interrupted by garbage collection.
  (run-with-idle-timer 1 nil #'my/setting/restore-gc-settings))

(add-hook 'after-init-hook #'my/setting/after-init-setup)

(setq package-enable-at-startup nil)

;; Use GPG's own default keyring (~/.gnupg) instead of package.el's
;; elpa/gnupg.  The package.el default is a Windows-style path like
;; "c:/msys64/home/leo/.emacs.d/elpa/gnupg"; GPG from MSYS2 treats it
;; as relative and resolves to "/home/leo/c:/...".  nil skips --homedir
;; entirely, so this works on both MSYS2 and native Linux.  Note that
;; package signing keys then live in the personal keyring.
(setq package-gnupghome-dir nil)

;; Bootstrap straight.el before init.el requires lisp/init-package.el, which
;; calls `straight-use-package' immediately.  This is straight's official
;; bootstrap snippet for Emacs 27+.
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        ;; `straight-base-dir' is the parent of the `straight/' directory.
        ;; Fall back to `user-emacs-directory' when it is not customized.
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      ;; install.el checks this to skip legacy bootstrap compatibility code.
      (bootstrap-version 7))
  ;; Download the installer only when straight.el has not been cloned yet.
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      ;; Run the downloaded installer from the response buffer.
      (goto-char (point-max))
      (eval-print-last-sexp)))
  ;; Load straight.el; later files can now use `straight-use-package'.
  (load bootstrap-file nil 'nomessage))

;; Initial frame size: 30 rows x 100 columns. At 300% scaling a row is ~60px
;; (screen 3840x2160, workarea height 2016), so the default 36 rows overflowed.
(add-to-list 'default-frame-alist '(height . 30))
(add-to-list 'default-frame-alist '(width . 100))
;; Inner padding between text and window edges; also applies in fullscreen.
(add-to-list 'default-frame-alist '(internal-border-width . 24))

;; Hide GUI chrome before the first frame is created to avoid flicker.
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)

;; Skip the splash screen so the first frame shows a usable buffer.
(setq inhibit-startup-screen t)

;; IosevkaTerm NFM at 12pt; :height is in 1/100 point.
(set-face-attribute 'default nil
                    :family "IosevkaTerm NFM"
                    :height 120)
;; Selection colour is set here as well, so the first frame uses it.
(set-face-attribute 'region nil :background "#dcdcdc")

;; Keep the echo area quiet: only emergency warnings are displayed.
(setq warning-minimum-level :emergency)

;; Disable both the audible bell and the visible flash.
(setq ring-bell-function 'ignore)
(setq visible-bell nil)

;; Store Custom changes in a separate file so init.el stays untouched.
(setq custom-file
      (expand-file-name "custom.el" user-emacs-directory))
