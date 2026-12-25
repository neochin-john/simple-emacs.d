#!/usr/bin/env bash
# Install MSYS2/UCRT64 packages used by this Emacs configuration.
# Run this script from the MSYS2 UCRT64 shell.
set -euo pipefail

if [[ "${MSYSTEM:-}" != "UCRT64" ]]; then
    echo "Error: run this script from the MSYS2 UCRT64 shell." >&2
    echo "Current MSYSTEM=${MSYSTEM:-<unset>}" >&2
    exit 1
fi

echo "==> Updating MSYS2 package databases"
if ! pacman -Syu --noconfirm; then
    cat <<'EOF'
pacman reported that the shell must be restarted.
Close this UCRT64 window, open a new UCRT64 terminal, and run this script again.
EOF
    exit 1
fi

packages=(
    # Base system and shell utilities.
    base
    filesystem
    msys2-runtime
    git
    jq
    openbsd-netcat
    tig
    tmux

    # Emacs and its rendering/font dependencies.
    mingw-w64-ucrt-x86_64-emacs
    mingw-w64-ucrt-x86_64-librsvg
    mingw-w64-ucrt-x86_64-ttf-iosevka-nerd
    mingw-w64-ucrt-x86_64-ttf-iosevkaterm-nerd

    # C/C++ toolchain.
    mingw-w64-ucrt-x86_64-clang
    mingw-w64-ucrt-x86_64-clang-tools-extra
    mingw-w64-ucrt-x86_64-compiler-rt
    mingw-w64-ucrt-x86_64-libc++
    mingw-w64-ucrt-x86_64-llvm
    mingw-w64-ucrt-x86_64-lldb
    mingw-w64-ucrt-x86_64-gdb

    # Language runtimes and language servers.
    mingw-w64-ucrt-x86_64-go
    mingw-w64-ucrt-x86_64-nodejs
    mingw-w64-ucrt-x86_64-python
    mingw-w64-ucrt-x86_64-python-pip
    mingw-w64-ucrt-x86_64-python-pipx
    mingw-w64-ucrt-x86_64-python-markdown
    mingw-w64-ucrt-x86_64-rustup
    mingw-w64-ucrt-x86_64-rust-analyzer

    # Command-line productivity tools.
    mingw-w64-ucrt-x86_64-fzf
    mingw-w64-ucrt-x86_64-lf
    mingw-w64-ucrt-x86_64-zoxide
    mingw-w64-ucrt-x86_64-ripgrep-all

    # Document rendering and Org Babel diagrams.
    mingw-w64-ucrt-x86_64-graphviz
    mingw-w64-ucrt-x86_64-texlive-bin
    mingw-w64-ucrt-x86_64-texlive-core
    mingw-w64-ucrt-x86_64-texlive-fonts-recommended
    mingw-w64-ucrt-x86_64-texlive-latex-extra
    mingw-w64-ucrt-x86_64-texlive-latex-recommended
    mingw-w64-ucrt-x86_64-texlive-pictures
    mingw-w64-ucrt-x86_64-texlive-plain-generic
)

echo "==> Installing ${#packages[@]} MSYS2 packages"
pacman -S --needed --noconfirm "${packages[@]}"

echo "==> Installing global npm tools"
# mermaid-cli powers org-babel's mermaid backend.
# vscode-langservers-extracted provides the TypeScript/HTML/CSS/JSON servers.
npm install -g @mermaid-js/mermaid-cli vscode-langservers-extracted

echo "==> Done. Verify with:"
echo "    emacs --version"
echo "    dot -V"
echo "    xelatex --version"
echo "    node --version"
echo "    npm list -g --depth=0"
