;;; init-edit.el --- Editing commands and helpers

;; Editing defaults applied in every buffer.
;; Highlight the delimiter matching point.
(show-paren-mode t)
;; Typing over an active region replaces it.
(delete-selection-mode t)
;; Remember recently visited files.
(recentf-mode t)
;; Use UTF-8 with LF line endings by default.
(prefer-coding-system 'utf-8-unix)

;; Do not write #file# autosave files.
(setq auto-save-default nil
      ;; Do not write file~ backups.
      make-backup-files nil)

;; Insert spaces instead of tabs.
(setq-default indent-tabs-mode nil)
;; Set the display width of one tab stop.
(setq-default tab-width 4)

;; Visualize tabs, indentation problems and a missing final newline; the
;; commented entries are checks deliberately left disabled.
(setq whitespace-style
      '(face
        tabs
        spaces
        ;; trailing
        ;; lines
        ;; space-before-tab
        ;; newline
        indentation
        empty
        space-after-tab
        space-mark
        tab-mark
        ;; newline-mark
        missing-newline-at-eof))
;; Mark line ends because the `trailing' style is disabled above.
(setq show-trailing-whitespace t)
;; Enable the visualization in all buffers.
(global-whitespace-mode t)

;; Clean up trailing whitespace on write.
(add-hook 'before-save-hook 'delete-trailing-whitespace)

;; Show diffs side by side in compare-buffer.
(use-package diffview)

;; Jump to recent changes in the current buffer.
(use-package goto-chg
  :bind ("C-," . goto-last-change))

;; Return to the previous cursor position.
(use-package goto-last-point
  ;; Keep the minor mode out of the mode line.
  :diminish
  :bind ("C-M-," . goto-last-point)
  ;; Enable it after startup.
  :hook (after-init . goto-last-point-mode))

;; Preview a position before jumping to it.
(use-package goto-char-preview
  :bind ([remap goto-char] . goto-char-preview))

;; Preview the target line while typing a line number.
(use-package goto-line-preview
  :bind ([remap goto-line] . goto-line-preview))

;; Shared implementation: move the region or current line by ARG lines.
(defun move-text-internal (arg)
   (cond
    ((and mark-active transient-mark-mode)
     (if (> (point) (mark))
            (exchange-point-and-mark))
     (let ((column (current-column))
              (text (delete-and-extract-region (point) (mark))))
       (forward-line arg)
       (move-to-column column t)
       (set-mark (point))
       (insert text)
       (exchange-point-and-mark)
       (setq deactivate-mark nil)))
    (t
     (beginning-of-line)
     (when (or (> arg 0) (not (bobp)))
       (forward-line)
       (when (or (< arg 0) (not (eobp)))
            (transpose-lines arg))
       (forward-line -1)))))

(defun move-text-down (arg)
   "Move region (transient-mark-mode active) or current line
  arg lines down."
   (interactive "*p")
   (move-text-internal arg))

(defun move-text-up (arg)
   "Move region (transient-mark-mode active) or current line
  arg lines up."
   (interactive "*p")
   (move-text-internal (- arg)))

;; Move the current line or active region up.
(global-set-key (kbd "M-<up>") 'move-text-up)
;; Move the current line or active region down.
(global-set-key (kbd "M-<down>") 'move-text-down)

;; Leave point on the next line (-1) for repeated duplications.
(setq duplicate-line-final-position -1)
;; Duplicate the current line or active region.
(global-set-key (kbd "M-S-<down>") #'duplicate-dwim)

;; multiple-cursors only replays self-insert-command on fake cursors. Unconditionally
;; rebind electric keys in the buffer local map (same approach as local-set-key for
;; < and >); save the previous binding for restore instead of hard-coding c-mode.
(defvar my/mc/keys-for-self-insert
  '("(" ")" "{" "}" "[" "]" "<" ">" "'" "\"" ";" "," ":")
  "Keys to rebind to self-insert-command while multiple-cursors-mode is active.")

(defvar-local my/mc/saved-local-keys nil
  "Alist of (KEY-STRING . COMMAND) saved before mc local key overrides.")

(defun my/mc/override-electric-keys ()
  (setq my/mc/saved-local-keys nil)
  (dolist (key my/mc/keys-for-self-insert)
    (let ((kbd (kbd key)))
      (push (cons key (key-binding kbd)) my/mc/saved-local-keys)
      (local-set-key kbd #'self-insert-command))))

(defun my/mc/restore-electric-keys ()
  (dolist (pair my/mc/saved-local-keys)
    (local-set-key (kbd (car pair)) (cdr pair)))
  (setq my/mc/saved-local-keys nil))

(use-package multiple-cursors
  ;; Add a cursor to every selected line.
  :bind (("C-S-c C-S-c" . mc/edit-lines)
         ;; Add the next match.
         ("C->" . mc/mark-next-like-this)
         ;; Add the previous match.
         ("C-<" . mc/mark-previous-like-this)
         ;; Add a cursor at every match.
         ("C-c C-<" . mc/mark-all-like-this)
         ;; Jump to the next match without adding a cursor.
         ("C-\"" . mc/skip-to-next-like-this)
         ;; Jump to the previous match without adding a cursor.
         ("C-:" . mc/skip-to-previous-like-this))
  :init
  ;; Register hooks at startup (always-defer delays :config until first use).
  ;; Electric keys must self-insert on fake cursors; restore bindings on exit.
  (add-hook 'multiple-cursors-mode-enabled-hook #'my/mc/override-electric-keys)
  (add-hook 'multiple-cursors-mode-disabled-hook #'my/mc/restore-electric-keys))

(defun insert-windows-clipboard ()
  "Insert the current content of the Windows clipboard at point using PowerShell and iconv.
Also remove Windows-style line endings (^M)."
  (interactive)
  (let ((clipboard-text
         (with-temp-buffer
           ;; PowerShell returns GBK text here; iconv converts it to UTF-8.
           (call-process-shell-command
            "powershell.exe -Command Get-Clipboard | iconv -f gbk -t utf-8"
            nil t)
           ;; Remove ^M (i.e. \r)
           (goto-char (point-min))
           (while (re-search-forward "\r" nil t)
             (replace-match ""))
           (buffer-string))))
    (insert clipboard-text)))

(defun my/edit/copy-range-line-number (arg)
  "Copy the current region's line range as \"#START-END\" to clipboard.
With prefix ARG (\\[universal-argument]), prompt for a base directory and
prepend the relative file path: \"@REL/PATH#START-END\"."
  (interactive "P")
  (if (use-region-p)
      (let* ((start (line-number-at-pos (region-beginning)))
             (end   (line-number-at-pos (region-end)))
             (range (if (= start end)
                        (format "#%d" start)
                      (format "#%d-%d" start end)))
             (prefix (when arg
                       (let ((base (read-directory-name "Base directory: ")))
                         (concat "@"
                                 (file-relative-name
                                  (buffer-file-name)
                                  base)))))
             (s     (concat prefix range)))
        (kill-new s)
        ;; Also set the GUI clipboard.
        (funcall interprogram-cut-function s)
        (message "Copied: %s" s))
    (user-error "No active region")))

(provide 'init-edit)
