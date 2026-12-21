;;; init-org.el --- Org mode setup

(use-package org
  ;; Emacs 31.1 ships Org 9.8.7.  Tell straight to use that stable built-in
  ;; copy instead of cloning Org 10 from the development `main' branch.
  :straight (:type built-in)
  :init
  ;; Expose the Markdown backend in the export dispatcher; org-export-backends
  ;; must be set before org.el is loaded.
  (setq org-export-backends '(ascii html icalendar latex odt md))
  ;; Keep all Org files in one directory and build the agenda from it.
  (setq org-directory (expand-file-name "~/org"))
  (unless (file-directory-p org-directory)
    (make-directory org-directory t))
  (setq org-modules nil
        org-agenda-files (list org-directory)
        org-todo-keywords
        '((sequence "TODO(t)" "DOING(i)" "|" "DONE(d)" "CANCEL(c)"))
        org-log-done 'time
        org-startup-indented nil
        org-startup-with-inline-images t
        org-hide-emphasis-markers t
        org-catch-invisible-edits 'smart
        org-special-ctrl-a/e t
        org-insert-heading-respect-content t
        org-confirm-babel-evaluate nil
        org-src-fontify-natively t
        org-src-tab-acts-natively t
        ;; Three quick capture targets under `org-directory'.
        org-capture-templates
        `(("t" "Todo" entry (file ,(expand-file-name "inbox.org" org-directory))
           "* TODO %?\n%U\n%a\n")
          ("n" "Note" entry (file ,(expand-file-name "notes.org" org-directory))
           "* %?\n%U\n%a\n")
          ("j" "Journal" entry
           (file+olp+datetree ,(expand-file-name "journal.org" org-directory))
           "* %?\n%U\n")))
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture)
         :map org-mode-map
         ("C-c A" . (lambda ()
                      (interactive)
                      (insert "#+ATTR_ORG: :width 800\n"))))
  :hook (org-babel-after-execute . org-redisplay-inline-images)
  :config
  (require 'org-tempo)
  (add-to-list 'org-structure-template-alist '("el" . "src emacs-lisp"))
  (add-to-list 'org-structure-template-alist '("py" . "src python"))
  ;; Load only the Babel languages that are actually used.
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t) (python . t) (shell . t)
     (C . t) (java . t) (js . t) (org . t)
     (dot . t) (plantuml . t) (mermaid . t)))
  ;; Export citations with Org's built-in `oc-csl' processor (backed by
  ;; `citeproc').  Style/locale files are looked up in `.emacs.d/org/csl';
  ;; a file can pick one with e.g. `#+cite_export: csl ieee.csl'.
  (require 'oc-csl)
  (setq org-cite-csl-styles-dir (expand-file-name "org/csl" user-emacs-directory)
        org-cite-csl-locales-dir (expand-file-name "org/csl" user-emacs-directory)
        org-cite-export-processors '((html csl)
                                     (t basic))))

(use-package citeproc)

(use-package ob-mermaid)

;; Minimal modern look; org-indent-mode stays off.
(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :init (setq org-auto-align-tags nil
              org-tags-column 0
              org-agenda-tags-column 0
              org-pretty-entities t
              org-ellipsis "…"))

;; Put the auto-generated HTML TOC in a fixed sidebar and highlight the
;; section currently in view while scrolling.  The CSS/JS snippet lives in
;; `toc-html.template' at the root of the Emacs directory.
(with-eval-after-load 'ox-html
  (let ((toc-template (expand-file-name "toc-html.template" user-emacs-directory)))
    (when (file-readable-p toc-template)
      (setq org-html-head-extra
            (with-temp-buffer
              (insert-file-contents toc-template)
              (buffer-string))))))

;; Configure the publish project on demand: pick the name, both directories
;; and the export format when the command runs instead of hard-coding them.
;; No sitemap is generated: write index.org and prev/next, Up/Home links by
;; hand in each Org file.
(defun my/org/set-publish-project ()
  "Choose a project name, both directories and export format for publishing."
  (interactive)
  ;; Publishing libraries are loaded lazily; load them before using them.
  (require 'ox-publish)
  (let* ((backend (completing-read "Publishing format: "
                                   '("html" "markdown") nil t))
         (name (read-string
                "Project name: "
                (format "notes-%s" (if (string= backend "markdown")
                                       "md" "html"))))
         (base (expand-file-name
                (read-directory-name "Base directory: " default-directory)))
         (pub (expand-file-name
               (read-directory-name "Publishing directory: ")))
         (html-p (string= backend "html"))
         (pub-func (if html-p
                       'org-html-publish-to-html
                     'org-md-publish-to-md)))
    (unless html-p
      (require 'ox-md))
    (setq org-publish-project-alist
          `((,name :base-directory ,base
             :base-extension "org"
             :recursive t
             :publishing-directory ,pub
             :publishing-function ,pub-func)))
    (message "Publish project \"%s\": %s -> %s (%s)"
             name base pub backend)))

(provide 'init-org)
