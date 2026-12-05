;;; init-markdown.el --- Markdown support

;; Use pandoc for preview/export; TOC generation is loaded alongside.
(use-package markdown-mode
  :config
  (use-package markdown-toc)
  ;; gfm = GitHub Flavored Markdown; -s standalone HTML; --mathjax for math.
  :init (setq markdown-command "pandoc -s -f gfm -t html --mathjax"))

(provide 'init-markdown)
