# Clone

```bash
# SSH, if a key is configured:
git clone git@github.com:neochin-john/simple-emacs.d.git ~/.emacs.d

# HTTPS alternative:
git clone https://github.com/neochin-john/simple-emacs.d.git ~/.emacs.d
```

The repository must end up in `~/.emacs.d` (with a default MSYS2 install,
`C:\msys64\home\<user>\.emacs.d`). If the directory already exists, move it
aside first, then start Emacs to let straight.el install the packages.

# Intro.

![screenshot](./docs/images/screenshot.png)

> Developed and tested on **Emacs 31.1** with **MSYS2 UCRT64** on Windows 11.
> Linux and macOS should work but are not fully tested.

A simple Emacs configuration with support for MSYS2 on Windows, encouraged by
[Centaur Emacs](https://github.com/seagle0128/.emacs.d). It favors fewer
variables and fewer key bindings, and manages all third-party packages with
[straight.el](https://github.com/radian-software/straight.el).

# Platforms

- **Windows 11 + MSYS2 UCRT64** (native Windows Emacs): the current daily
  environment and the most complete setup. See the step-by-step guide:
  - [English](./platform-install/win11-msys2/install.md)
  - [中文](./platform-install/win11-msys2/install-zh.md)
- **Linux / macOS**: platform-specific paths, fonts, proxy and
  `exec-path-from-shell` handling are kept, but only Linux was tested earlier.

On Windows, Emacs reads its config from the MSYS2 home, i.e.
`<MSYS2-root>\home\<user>\.emacs.d` (usually `C:\msys64\home\<user>\.emacs.d`),
not from `C:\Users\<user>\.emacs.d`. The install guide covers MSYS2 packages,
Windows-side tools, fonts, LaTeX, Org Babel diagram tools, and first launch.

# AI

Provider keys and models live in `llm-provider.el`, which is gitignored. Copy
the committed template and fill in your own values:

```bash
cd ~/.emacs.d
cp llm-provider.el.template llm-provider.el
```

Then edit `llm-provider.el` and replace `"YOUR KEY"` for each provider you use.
The file is loaded lazily the first time gptel is called, so Emacs still starts
fine without it; only the AI commands are unavailable.

```lisp
;; Simplified to one provider entry; the first provider and its first
;; model become the gptel defaults.
(defconst my/llm/providers
  '((deepseek
     :name "DeepSeek"
     :factory gptel-make-deepseek
     :key "YOUR KEY"
     :models ("deepseek-flash" "deepseek-v4-pro"))))
```

[gptel](https://github.com/karthink/gptel) provides the chat UI and backend
switching. `wingman` (local llama.cpp infill) is configured as well.

# Layout

| Path | Purpose |
| --- | --- |
| `early-init.el` | GC tuning, package/GPG setup, straight.el bootstrap, first-frame UI |
| `init.el` | adds `lisp/` to `load-path`, requires the modules, loads `custom.el` last |
| `lisp/init-*.el` | one module per feature area, third-party packages via `use-package` |
| `custom.el` | machine-local Custom settings, loaded last on purpose |
| `llm-provider.el.template` | key-free template for AI providers |
| `platform-install/win11-msys2/` | reproducible Windows 11 + MSYS2 setup scripts and guides |
| `docs/images/` | screenshots used by this README |

Load order is defined in `init.el`:

```lisp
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
(require 'init-eglot)
(require 'init-c)
(require 'init-python)
(require 'init-web)
(require 'init-go)
(require 'init-rust)

;; Debug support.
(require 'init-dbg)

;; AI helpers.
(require 'init-ai)
```

# Features

- **Completion and navigation**: ivy/counsel, company, yasnippet, projectile,
  treemacs, ace-window.
- **Editing**: multiple-cursors, move-text, goto-last-point, whitespace
  visualization, trailing-whitespace cleanup on save, duplicate-line helper.
- **Language support**: Eglot for every `prog-mode` buffer except Emacs Lisp,
  using built-in ElDoc, Xref, Imenu and Company integration plus Flymake
  diagnostics; CMake via neocmakelsp.
- **Debugging**: dap-mode loaded on demand via F5, with templates for C/C++,
  Rust, Python, Go and Node.
- **Org mode**: agenda and three capture templates (`t` todo, `n` note,
  `j` journal) under `~/org`, `org-modern`, inline images, Org Babel for
  emacs-lisp, python, shell, C, Java, JS, Org, dot, PlantUML and Mermaid.
- **Documents**: LaTeX with `xelatex` and PDF re-rendering, Markdown via pandoc.
- **Version control**: magit, plus smerge-mode for conflict markers.
- **AI**: gptel with multiple OpenAI-compatible providers, plus wingman.
- **Networking**: `my/proxy/enable`, `my/proxy/disable`, `my/proxy/toggle`
  (defaults to `127.0.0.1:7890`).

# Usage

## Some useful tips

| case                          | command                  | key binding |
|-------------------------------|--------------------------|-------------|
| show projects tree (treemacs) | treemacs                 | M-0         |
| switch windows                | ace-window               | M-o         |
| org agenda                    | org-agenda               | C-c a       |
| org capture                   | org-capture              | C-c c       |
| insert Org image width attr   | (inline lambda)          | C-c A       |
| search in project (ag)        | counsel-ag               |             |
| snippet code                  | ivy-yasnippet            | C-c C-y     |
| jump to definition            | xref-find-definitions    | M-.         |
| jump back (after M-.)         | xref-pop-marker-stack    | M-,         |
| find references               | xref-find-references     | M-?         |
| code actions at point         | eglot-code-actions       |             |
| recent files                  | counsel-recentf          |             |
| switch pyvenv (python)        | pyvenv-workon            |             |
| toggle debugger               | my/dap-toggle            | F5          |
| git status                    | magit-status             |             |

## For writing Org documents

| case | command | key binding |
| --- | --- | --- |
| open agenda | `org-agenda` | `C-c a` |
| capture a todo / note / journal | `org-capture` | `C-c c` |
| insert `#+ATTR_ORG: :width 800` | inline command | `C-c A` |
| execute a Babel block | `org-babel-execute-src-block` | `C-c C-c` |

Diagrams need the external tools listed in the install guide: Graphviz for
`dot`, Node + `@mermaid-js/mermaid-cli` for `mermaid`, Java plus
`plantuml.jar` for PlantUML (`org-plantuml-jar-path`).

## For writing LaTeX documents

| case                             | command            | key binding |
|----------------------------------|--------------------|-------------|
| run tex command (compile pdf...) | TeX-command-master | C-c C-c     |
| view pdf (after compiled)        | TeX-view           | C-c C-v     |

It's convenient to view the updated PDF after each compile:

- Use `M-x view-file` to open `target.pdf`.
- Then enable `auto-revert-mode`.
