;;; init-basic.el --- Basic Emacs settings

;; `inhibit-startup-screen' and the region face are set in early-init.el.
;; Frame title: buffer name in brackets, followed by the visited file's
;; absolute path (empty for non-file buffers).
(setq frame-title-format '("" "[%b] %f")
      line-number-mode t                ; Mode line: current line number.
      column-number-mode t              ; Mode line: current column number.
      size-indication-mode t)           ; Mode line: buffer size.

;; Append the parent directory in <...> to buffers that share a name.
(setq uniquify-buffer-name-style 'post-forward-angle-brackets)

;; Show line numbers in the left fringe of every buffer.  Unlike
;; `line-number-mode' above, this numbers all lines, not just the current one.
(global-display-line-numbers-mode t)

;; Draw a vertical guide at column `fill-column' in every buffer.
(global-display-fill-column-indicator-mode t)
(setq-default fill-column 100)

;; Scroll pixel by pixel with the mouse wheel.  Only meaningful on a
;; graphical display.  This avoids the stutter seen when line-based scrolling
;; repeatedly redraws an inline image taller than the window (e.g. a tall
;; SVG/PNG under an Org `#+RESULTS:' block).
(when (display-graphic-p)
  (pixel-scroll-precision-mode 1))

;; Persist minibuffer history across sessions (searches, commands, etc.).
(savehist-mode 1)
(setq history-length 1000)
(setq history-delete-duplicates t)
(setq savehist-autosave-interval 60)

;; Small always-useful packages.  All are deferred by `use-package-always-defer'.
;; wgrep: edit grep/occur result buffers directly and write changes back.
(use-package wgrep)
;; diminish: hide minor-mode lighters from the mode line to reduce clutter.
(use-package diminish)
;; bind-key: provides `bind-key' / `unbind-key' used by use-package's :bind.
(use-package bind-key
  :straight (:type built-in))
;; hydra: bind a prefix key to a reusable, sticky command group.
(use-package hydra)
;; which-key: pop up a list of possible completions after a prefix key.
(use-package which-key
  :straight (:type built-in)
  :diminish                      ; Hide "WhichKey" from the mode line.
  :hook (after-init . which-key-mode))

;; Dark color theme.  Loading is disabled; uncomment the :config block to use.
(use-package gruber-darker-theme)

;; nyan-mode: draw a Nyan Cat progress bar in the mode line.
(use-package nyan-mode
  :config (setq nyan-bar-length 16)  ; Bar width in characters.
  :hook (after-init . nyan-mode))

;; On Windows, programs listed one per line in `gbk-programs.txt' (in the root
;; of this configuration) expect command-line arguments in the ANSI codepage,
;; which is GBK on Chinese Windows.  This includes cmdproxy.exe -> cmd.exe used
;; by `shell-command', and the native MinGW Ghostscript/Poppler/MuPDF programs
;; used by `doc-view' to render PDFs.  Encode arguments/input as GBK so Chinese
;; file paths are not turned into mojibake, while decoding output as UTF-8.
;; Elsewhere, use UTF-8 for the X selection/clipboard.
(if sys/win32p
    (let ((programs-file (expand-file-name "gbk-programs.txt"
                                            user-emacs-directory)))
      (when (file-readable-p programs-file)
        (let (names)
          (with-temp-buffer
            (insert-file-contents programs-file)
            (dolist (line (split-string (buffer-string) "\r?\n" t))
              (let ((name (string-trim line)))
                (unless (string-empty-p name)
                  (push name names)))))
          (when names
            (add-to-list 'process-coding-system-alist
                         (cons (regexp-opt names) '(utf-8 . gbk)))))))
  (set-selection-coding-system 'utf-8))

;; A GUI Emacs (launched from Dock/desktop) or a daemon started by systemd or
;; launchd inherits only a minimal environment, missing PATH entries that were
;; set in shell startup files.  Start a login (-l) and interactive (-i) shell
;; to load those files, then copy PATH/MANPATH/exec-path back into Emacs.
;; Only needed on Mac/Linux GUI or in daemon mode; a terminal-launched Emacs
;; already has the right environment.
(when (or sys/mac-x-p sys/linux-x-p (daemonp))
  (use-package exec-path-from-shell
    :custom (exec-path-from-shell-arguments '("-l" "-i"))
    :init (exec-path-from-shell-initialize)))

;; Multi-font fallback: the default face uses IosevkaTerm NFM; characters
;; missing from it are looked up in the fontset chain below.  Emoji (e.g.
;; U+1F30E 🌎) use Segoe UI Emoji, other symbols use Segoe UI Symbol, and
;; any remaining missing glyphs fall back to Segoe UI Symbol as a last resort.
(when sys/win32p
  (set-fontset-font t 'emoji "Segoe UI Emoji")
  (set-fontset-font t 'symbol "Segoe UI Symbol")
  (set-fontset-font t nil "Segoe UI Symbol" nil 'append))

;; Advertise SVG support even if this build omitted it from `image-types'.
(setq image-types (cons 'svg image-types))
(provide 'init-basic)
