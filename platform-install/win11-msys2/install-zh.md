# Windows 11 + MSYS2 UCRT64 Emacs 环境安装说明

目标：在新机器上按本文顺序执行，即可复现当前 Emacs 配置所需的系统包、命令行工具和私有配置，
首次启动后由 straight.el 自动安装 Emacs Lisp 包。

适用配置：Windows 11 + MSYS2 UCRT64 原生 Windows Emacs（当前为 Emacs 31.1）。
配置仓库：<https://github.com/neochin-john/simple-emacs.d>（`master` 分支）。

## 0. 前置说明

- Emacs 读取的配置目录是 **`C:\msys64\home\<用户名>\.emacs.d`**，
  不是 `C:\Users\<用户名>\.emacs.d`。下面所有 `~` 都指 MSYS2 的 home。
- 需要可用的网络。首次启动 Emacs 时 straight.el 会 clone 所有包。
- 如果需要代理，配置里提供了 `M-x my/proxy/enable` / `my/proxy/disable` /
  `my/proxy/toggle`，默认监听 `127.0.0.1:7890`。

## 1. 安装 MSYS2

用 winget 安装（推荐）：

```powershell
winget install --id MSYS2.MSYS2 --exact --accept-package-agreements --accept-source-agreements
```

或从 MSYS2 官网下载安装器：<https://www.msys2.org/>

安装完成后打开 **MSYS2 UCRT64** 终端（不是 MSYS、MINGW64 或 PowerShell）。

## 2. 克隆 Emacs 配置

在 MSYS2 UCRT64 终端执行：

```bash
cd ~
git clone git@github.com:neochin-john/simple-emacs.d.git .emacs.d
# 如果没有配置 SSH key，可改用 HTTPS：
# git clone https://github.com/neochin-john/simple-emacs.d.git .emacs.d
```

如果目标机器已经有一份配置，跳过此步，确认目录为 `~/.emacs.d` 即可。

## 3. 安装 MSYS2 / UCRT64 系统包

仍在 MSYS2 UCRT64 终端执行：

```bash
cd ~/.emacs.d/platform-install/win11-msys2
bash msys2-install.sh
```

脚本会：

1. 执行 `pacman -Syu` 更新系统；如果提示需要重启终端，关闭当前 UCRT64 窗口，
   重新打开 UCRT64 终端后再运行一次脚本。
2. 安装当前环境显式安装过的 MSYS2 包（见下表）。
3. 用 npm 安装 Org Babel / 语言服务器需要的全局工具：
   `@mermaid-js/mermaid-cli` 和 `vscode-langservers-extracted`。

安装的 MSYS2 包分组（表中部分名称省略了 `mingw-w64-ucrt-x86_64-` 前缀，脚本中为完整包名）：

| 分组 | 包 |
| --- | --- |
| 基础系统 | `base`, `filesystem`, `msys2-runtime`, `git`, `jq`, `openbsd-netcat`, `tig`, `tmux` |
| Emacs 与字体 | `mingw-w64-ucrt-x86_64-emacs`, `mingw-w64-ucrt-x86_64-librsvg`, `mingw-w64-ucrt-x86_64-ttf-iosevka-nerd`, `mingw-w64-ucrt-x86_64-ttf-iosevkaterm-nerd` |
| 编译工具链 | `mingw-w64-ucrt-x86_64-clang`, `clang-tools-extra`, `compiler-rt`, `libc++`, `llvm`, `lldb`, `gdb` |
| 语言运行时 | `mingw-w64-ucrt-x86_64-go`, `nodejs`, `python`, `python-pip`, `python-pipx`, `python-markdown`, `rustup`, `rust-analyzer` |
| 命令行工具 | `mingw-w64-ucrt-x86_64-fzf`, `lf`, `zoxide`, `ripgrep-all` |
| 文档与图表 | `mingw-w64-ucrt-x86_64-graphviz`, `texlive-bin`, `texlive-core`, `texlive-fonts-recommended`, `texlive-latex-extra`, `texlive-latex-recommended`, `texlive-pictures`, `texlive-plain-generic` |

字体包安装后若 Emacs 里还没出现 IosevkaTerm NFM，注销或重启 Windows 一次。

## 4. 安装 Windows 侧工具

新开一个 PowerShell 窗口（普通 PowerShell 即可，不需要管理员），执行：

```powershell
cd C:\msys64\home\<用户名>\.emacs.d\platform-install\win11-msys2
powershell -NoProfile -ExecutionPolicy Bypass -File .\winget-install.ps1
```

脚本安装的是 Emacs 配置会用到、或当前机器常用的 Windows 侧工具：

| 分组 | winget ID |
| --- | --- |
| 终端与压缩 | `7zip.7zip`, `Microsoft.WindowsTerminal`, `Alacritty.Alacritty` |
| 命令行 | `Git.Git`, `sharkdp.fd`, `junegunn.fzf`, `BurntSushi.ripgrep.GNU`, `ajeetdsouza.zoxide`, `gokcehan.lf`, `ezwinports.make` |
| 文档 | `JohnMacFarlane.Pandoc` |
| 运行时 | `OpenJS.NodeJS.22`, `Python.Python.3.12`, `Python.Launcher`, `Python.PythonInstallManager`, `GoLang.Go`, `Rustlang.Rustup`, `EclipseAdoptium.Temurin.11.JDK` |
| 构建工具 | `Kitware.CMake`, `Ninja-build.Ninja`, `LLVM.LLVM`, `Ccache.Ccache` |
| VC 运行库 | `Microsoft.VCRedist.2015+.x64`, `...x86`, `Microsoft.VCRedist.2010.x64`, `...x86` |

脚本是幂等的：已安装的包会跳过。需要额外安装 Visual Studio、CUDA、Wireshark、
WSL、WinDbg 等可选软件时，用：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\winget-install.ps1 -IncludeOptional
```

如果想完整复刻当前机器的所有 winget 应用（包括微信、QQ 等个人软件），可以用：

```powershell
winget export -o winget-export.json --accept-source-agreements
winget import -i winget-export.json --accept-package-agreements --accept-source-agreements
```

## 5. 准备本地私有配置

`.emacs.d/llm-provider.el` 含 API key，已被 `.gitignore` 忽略，不会随仓库分发。
新机器需要从模板复制并修改：

```bash
cd ~/.emacs.d
cp llm-provider.example.el llm-provider.el
```

然后编辑 `llm-provider.el`，把 `"REPLACE_ME"` 换成自己的 key，并按需增删 provider 和模型。
配置会在第一次调用 gptel 时延迟加载这个文件；不复制也能正常启动 Emacs，只是 gptel 不可用。

## 6. 首次启动 Emacs

在 MSYS2 UCRT64 终端执行：

```bash
emacs
```

首次启动会：

- bootstrap straight.el；
- clone 并构建所有 `use-package` 声明的 Emacs 包；
- 生成 `~/.emacs.d/straight/`、`~/.emacs.d/eln-cache/` 等缓存目录。

这些目录都已在 `.gitignore` 里忽略。首次启动可能需要几分钟，取决于网络速度。

## 7. 验证

在 MSYS2 UCRT64 终端检查关键命令：

```bash
emacs --version
dot -V                         # Graphviz，Org Babel dot 示例
xelatex --version              # LaTeX，init-tex.el 默认 XeLaTeX
node --version
npm list -g --depth=0          # 应包含 mermaid-cli 和 vscode-langservers-extracted
python --version
rg --version
gpg --version
```

在 PowerShell 中检查：

```powershell
fd --version
pandoc --version
git --version
```

在 Emacs 中可验证：

- `M-x org-agenda`：应能打开 agenda；
- `C-c A`：在 Org 文件中插入 `#+ATTR_ORG: :width 800`；
- `M-x gptel`：首次调用时加载 `llm-provider.el` 并构造后端；
- 打开 `E:\doc\源码阅读\ggml.org`(若存在) 可执行 dot/mermaid Babel 示例。

## 8. 可选：PlantUML

当前配置启用了 `ob-plantuml`，但这台机器的包清单里没有 Java/PlantUML，
所以 PlantUML 示例需要额外准备：

```powershell
winget install --id EclipseAdoptium.Temurin.11.JDK --exact --accept-package-agreements --accept-source-agreements
```

然后下载 `plantuml.jar`，在 Emacs 中配置 `org-plantuml-jar-path` 指向它，或把
`plantuml` 命令加入 PATH。未配置时，不影响 dot / mermaid 示例。

## 9. 已知注意事项

- early-init.el 已设置 `(setq package-gnupghome-dir nil)`，GPG 使用默认 `~/.gnupg`，
  不需要 MSYS2 路径转换。
- `package.el` 默认被禁用，Emacs 包由 straight.el 管理；不要混用两套包管理器。
- MSYS2 的 GPG、curl 等是 POSIX 程序；不要在 Emacs 里手工拼 `C:/...` 形式路径给它们。
- 如果 `fd` / `pandoc` 在 Emacs 中找不到，检查 Windows PATH 是否包含
  `%LOCALAPPDATA%\Microsoft\WindowsApps`、`C:\Program Files\Pandoc` 和 winget 的安装目录。
