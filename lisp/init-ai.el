;;; init-ai.el --- AI tooling configuration -*- lexical-binding: t; -*-

;; Provider data is private and loaded only when gptel is first used.
(defun my/llm-load-providers ()
  "Load the local llm-provider.el file if it exists."
  (let ((file (expand-file-name "llm-provider.el" user-emacs-directory)))
    (when (file-exists-p file)
      (load file nil t))))

;; Build every backend from the same data shape; factory defaults to OpenAI.
(defun my/llm-build-backend (entry)
  "Build a gptel backend from provider ENTRY."
  (let* ((provider (car entry))
         (opts (cdr entry))
         (name (plist-get opts :name))
         (factory (or (plist-get opts :factory) #'gptel-make-openai))
         (args (list name
                     :stream t
                     :key (lambda ()
                            (plist-get (cdr (assq provider my/llm/providers))
                                       :key))
                     :models (plist-get opts :models))))
    (dolist (keyword '(:host :protocol :endpoint))
      (when (plist-member opts keyword)
        (setq args (append args (list keyword (plist-get opts keyword))))))
    (cons provider (apply factory args))))

;; Provider data is loaded lazily with gptel from llm-provider.el.
(use-package gptel
  :straight t
  :commands (gptel gptel-send)
  :config
  (my/llm-load-providers)

  ;; Avoid curl escape on Windows: use `--data-binary @xx.json'.
  (when sys/win32p
    (setq gptel-curl-file-size-threshold 0))

  (when (bound-and-true-p my/llm/providers)
    (setq my/llm/backends
          (mapcar #'my/llm-build-backend my/llm/providers))
    (setq gptel-backends
          (mapcar #'cdr my/llm/backends))

    ;; The first provider and its first model are the defaults.
    (let* ((default (car my/llm/backends))
           (provider (car default))
           (backend (cdr default))
           (model (car (plist-get (cdr (assq provider my/llm/providers))
                                  :models))))
      (setq gptel-backend backend)
      (setq gptel-model (format "%s" model)))))

(use-package wingman
  :straight (:type git :host github :repo "mjrusso/wingman")
  :defer t

  :init
  ;; No prefix map until you set `wingman-prefix-key' (e.g. "C-c w").
  (setq wingman-prefix-key nil)

  ;; :hook (prog-mode . wingman-mode)

  :config
  (setq wingman-log-level 4)
  (setq wingman-ring-n-chunks 16)
  (setq wingman-llama-endpoint "http://127.0.0.1:6666/infill")

  (when (fboundp 'modus-themes-get-color-value)
    (set-face-attribute 'wingman-overlay-face nil
                        :foreground (modus-themes-get-color-value 'red-warmer)
                        :background (modus-themes-get-color-value 'bg-inactive)))

  (add-to-list 'wingman-disable-predicates
               (lambda ()
                 (or (derived-mode-p 'envrc-file-mode)
                     (derived-mode-p 'direnv-envrc-mode)
                     (when buffer-file-name
                       (let ((fname (file-name-nondirectory buffer-file-name)))
                         (or (string-equal ".env" fname)
                             (string-equal ".envrc" fname)
                             (string-prefix-p ".localrc" fname))))))))

(provide 'init-ai)
;;; init-ai.el ends here
