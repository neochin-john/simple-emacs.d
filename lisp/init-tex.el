;;; init-tex.el --- LaTeX support

;; Use the biblatex dialect so entry types such as @software are recognized
;; by bibtex-mode (including `bibtex-url').
(setq bibtex-dialect 'biblatex)

;; XeLaTeX with synctex is the default compile command.
(use-package auctex
  :hook ((LaTex-mode . TeX-fold-mode)
	 (LaTeX-mode . LaTeX-math-mode)
	 (LaTeX-mode . TeX-source-correlate-mode)
	 (LaTeX-mode . TeX-PDF-mode)
	 (LaTeX-mode . (lambda ()
			 (add-to-list 'TeX-command-list
				      '("XeLaTeX" "%`xelatex --synctex=1%(mode)%' %t" TeX-run-TeX nil t))
			 (setq TeX-command-default "XeLaTeX")))))

;; latexmk integration for AUCTeX.
(use-package auctex-latexmk)

;; Company backends for AUCTeX macros and environments.
(use-package company-auctex)

;; Keep visual embellishments minimal: no block alignment or inline images.
(use-package magic-latex-buffer
  :hook (TeX-update-style . magic-latex-buffer)
  :init
  (setq magic-latex-enable-block-highlight t
	magic-latex-enable-suscript t
	magic-latex-enable-pretty-symbols t
	magic-latex-enable-block-align nil
	magic-latex-enable-inline-image nil))

;; Company backends for RefTeX labels and citations.
(use-package company-reftex)

(provide 'init-tex)
