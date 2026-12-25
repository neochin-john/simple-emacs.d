# Windows 11 + MSYS2 UCRT64 Emacs Setup Guide

[中文版说明](./install-zh.md)

Goal: follow the steps below on a new machine to reproduce the system packages,
command-line tools, and private config required by this Emacs setup. Emacs Lisp
packages are installed automatically by straight.el on the first launch.

Applies to: Windows 11 + MSYS2 UCRT64 native Windows Emacs (currently Emacs 31.1).
Config repo: <https://github.com/neochin-john/simple-emacs.d> (`master` branch).

## 0. Before you start

- Emacs reads its config from **`C:\msys64\home\<username>\.emacs.d`**,
  not `C:\Users\<username>\.emacs.d`. Every `~` below means the MSYS2 home.
- Network access is required. straight.el clones all packages on the first
  Emacs launch.
- If you need a proxy, the config provides `M-x my/proxy/enable` /
  `my/proxy/disable` / `my/proxy/toggle`, listening on `127.0.0.1:7890` by
  default.

## 1. Install MSYS2

Install with winget (recommended):

```powershell
winget install --id MSYS2.MSYS2 --exact --accept-package-agreements --accept-source-agreements
```

Or download the installer from the official site: <https://www.msys2.org/>

After installation, open the **MSYS2 UCRT64** terminal (not MSYS, MINGW64, or
PowerShell).

## 2. Clone the Emacs config

Run in the MSYS2 UCRT64 terminal:

```bash
cd ~
git clone git@github.com:neochin-john/simple-emacs.d.git .emacs.d
# If no SSH key is configured, use HTTPS instead:
# git clone https://github.com/neochin-john/simple-emacs.d.git .emacs.d
```

If the target machine already has a copy of the config, skip this step and just
make sure the directory is `~/.emacs.d`.

## 3. Install MSYS2 / UCRT64 system packages

Still in the MSYS2 UCRT64 terminal:

```bash
cd ~/.emacs.d/platform-install/win11-msys2
bash msys2-install.sh
```

The script will:

1. Run `pacman -Syu` to update the system. If you are told to restart the
   terminal, close the current UCRT64 window, reopen a UCRT64 terminal, and run
   the script again.
2. Install the MSYS2 packages that were explicitly installed on the current
   machine (see the table below).
3. Install the global tools needed by Org Babel / language servers with npm:
   `@mermaid-js/mermaid-cli` and `vscode-langservers-extracted`.

MSYS2 package groups (some names below omit the `mingw-w64-ucrt-x86_64-`
prefix; the script uses full package names):

| Group | Packages |
| --- | --- |
| Base system | `base`, `filesystem`, `msys2-runtime`, `git`, `jq`, `openbsd-netcat`, `tig`, `tmux` |
| Emacs and fonts | `mingw-w64-ucrt-x86_64-emacs`, `mingw-w64-ucrt-x86_64-librsvg`, `mingw-w64-ucrt-x86_64-ttf-iosevka-nerd`, `mingw-w64-ucrt-x86_64-ttf-iosevkaterm-nerd` |
| Build toolchain | `mingw-w64-ucrt-x86_64-clang`, `clang-tools-extra`, `compiler-rt`, `libc++`, `llvm`, `lldb`, `gdb` |
| Language runtimes | `mingw-w64-ucrt-x86_64-go`, `nodejs`, `python`, `python-pip`, `python-pipx`, `python-markdown`, `rustup`, `rust-analyzer` |
| Command-line tools | `mingw-w64-ucrt-x86_64-fzf`, `lf`, `zoxide`, `ripgrep-all` |
| Docs and diagrams | `mingw-w64-ucrt-x86_64-graphviz`, `texlive-bin`, `texlive-core`, `texlive-fonts-recommended`, `texlive-latex-extra`, `texlive-latex-recommended`, `texlive-pictures`, `texlive-plain-generic` |

After installing the font packages, if IosevkaTerm NFM does not show up in
Emacs, sign out or restart Windows once.

## 4. Install Windows-side tools

Open a new PowerShell window (regular PowerShell is fine, no admin needed) and
run:

```powershell
cd C:\msys64\home\<username>\.emacs.d\platform-install\win11-msys2
powershell -NoProfile -ExecutionPolicy Bypass -File .\winget-install.ps1
```

The script installs Windows-side tools used by the Emacs config or commonly
used on the current machine:

| Group | winget ID |
| --- | --- |
| Terminal and archiving | `7zip.7zip`, `Microsoft.WindowsTerminal`, `Alacritty.Alacritty` |
| Command line | `Git.Git`, `sharkdp.fd`, `junegunn.fzf`, `BurntSushi.ripgrep.GNU`, `ajeetdsouza.zoxide`, `gokcehan.lf`, `ezwinports.make` |
| Documentation | `JohnMacFarlane.Pandoc` |
| Runtimes | `OpenJS.NodeJS.22`, `Python.Python.3.12`, `Python.Launcher`, `Python.PythonInstallManager`, `GoLang.Go`, `Rustlang.Rustup`, `EclipseAdoptium.Temurin.11.JDK` |
| Build tools | `Kitware.CMake`, `Ninja-build.Ninja`, `LLVM.LLVM`, `Ccache.Ccache` |
| VC runtimes | `Microsoft.VCRedist.2015+.x64`, `...x86`, `Microsoft.VCRedist.2010.x64`, `...x86` |

The script is idempotent: already-installed packages are skipped. To install
optional software such as Visual Studio, CUDA, Wireshark, WSL, or WinDbg:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\winget-install.ps1 -IncludeOptional
```

To fully replicate every winget app on the current machine (including personal
apps such as WeChat and QQ):

```powershell
winget export -o winget-export.json --accept-source-agreements
winget import -i winget-export.json --accept-package-agreements --accept-source-agreements
```

## 5. Prepare the local private config

`.emacs.d/llm-provider.el` contains API keys, is ignored by `.gitignore`, and is
not distributed with the repo. On a new machine, copy it from the template and
edit it:

```bash
cd ~/.emacs.d
cp llm-provider.example.el llm-provider.el
```

Then edit `llm-provider.el`, replace `"REPLACE_ME"` with your own key, and add or
remove providers and models as needed. The file is loaded lazily on the first
gptel call. Emacs still starts fine without it, but gptel will not be usable.

## 6. First Emacs launch

In the MSYS2 UCRT64 terminal:

```bash
emacs
```

The first launch will:

- bootstrap straight.el;
- clone and build all Emacs packages declared with `use-package`;
- generate cache directories such as `~/.emacs.d/straight/` and
  `~/.emacs.d/eln-cache/`.

These directories are all ignored in `.gitignore`. The first launch may take a
few minutes, depending on network speed.

## 7. Verification

Check the key commands in the MSYS2 UCRT64 terminal:

```bash
emacs --version
dot -V                         # Graphviz, for the Org Babel dot example
xelatex --version              # LaTeX, default engine in init-tex.el
node --version
npm list -g --depth=0          # should list mermaid-cli and vscode-langservers-extracted
python --version
rg --version
gpg --version
```

Check in PowerShell:

```powershell
fd --version
pandoc --version
git --version
```

Check in Emacs:

- `M-x org-agenda`: should open the agenda;
- `C-c A`: insert `#+ATTR_ORG: :width 800` in an Org file;
- `M-x gptel`: loads `llm-provider.el` and builds backends on the first call;
- open `E:\doc\源码阅读\ggml.org` (if present) and run the dot/mermaid Babel
  examples.

## 8. Optional: PlantUML

The current config enables `ob-plantuml`, but this machine's package list has no
Java/PlantUML, so the PlantUML example needs extra setup:

```powershell
winget install --id EclipseAdoptium.Temurin.11.JDK --exact --accept-package-agreements --accept-source-agreements
```

Then download `plantuml.jar` and set `org-plantuml-jar-path` in Emacs to point
to it, or add the `plantuml` command to PATH. Without this, the dot / mermaid
examples are unaffected.

## 9. Known notes

- `early-init.el` sets `(setq package-gnupghome-dir nil)`, so GPG uses the
  default `~/.gnupg` and no MSYS2 path conversion is needed.
- `package.el` is disabled by default; Emacs packages are managed by
  straight.el. Do not mix the two package managers.
- MSYS2's GPG, curl, etc. are POSIX programs; do not manually pass `C:/...`-style
  paths to them from Emacs.
- If `fd` / `pandoc` cannot be found in Emacs, check that the Windows PATH
  includes `%LOCALAPPDATA%\Microsoft\WindowsApps`, `C:\Program Files\Pandoc`,
  and the winget install directories.
