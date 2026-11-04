#!/bin/sh
#
# install_mitos.sh — 安装/更新 mitos 并完成首次配置
# 兼容 POSIX sh（dash / busybox ash / bash），可通过 `curl ... | sh` 直接执行
#
set -eu

CONFIG_URL="https://raw.githubusercontent.com/yjsx86/dotfile/refs/heads/main/.config/mitos/config.toml"
INSTALL_URL="https://mitos.computer/install.sh"
CONFIG_DIR="$HOME/.config/mitos"
CONFIG_FILE="$CONFIG_DIR/config.toml"
ZSHRC="$HOME/.zshrc"
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

# ---------- 1) 判断 ms 命令是否存在 ----------
if command -v ms >/dev/null 2>&1; then
    # 1.1) 已存在：执行安装脚本更新到最新版，之后退出
    echo ">>> 检测到 ms 命令已存在，更新 mitos 到最新版..."
    curl -fsSL "$INSTALL_URL" | sh
    echo ">>> 更新完成，退出脚本。"
    exit 0
else
    # 1.2) 不存在：执行安装脚本安装最新版，并继续后续配置
    echo ">>> 未检测到 ms 命令，安装最新版 mitos..."
    curl -fsSL "$INSTALL_URL" | sh
fi

# ---------- 2) 新安装 mitos 后的配置 ----------

# 2.1) 下载 config.toml 到 ~/.config/mitos/config.toml
mkdir -p "$CONFIG_DIR"
if [ -f "$CONFIG_FILE" ]; then
    BACKUP="$CONFIG_FILE.bak.$(date +%Y%m%d%H%M%S)"
    cp "$CONFIG_FILE" "$BACKUP"
    echo ">>> 已有配置文件，备份到: $BACKUP"
fi
curl -fsSL "$CONFIG_URL" -o "$CONFIG_FILE"
echo ">>> 配置文件已下载到: $CONFIG_FILE"

# 2.2) 在 ~/.zshrc 第一行插入 PATH，若已存在则跳过（幂等）
touch "$ZSHRC"
if grep -qF "$PATH_LINE" "$ZSHRC"; then
    echo ">>> ~/.zshrc 中已存在 PATH 配置，跳过插入。"
else
    sed -i "1i $PATH_LINE" "$ZSHRC"
    echo ">>> 已在 ~/.zshrc 第一行插入 PATH 配置。"
fi

# 尝试加载 zshrc（仅在脚本子进程内生效；加容错，zshrc 中若有 zsh 专有语法也不会中断脚本）
# shellcheck disable=SC1090
. "$ZSHRC" >/dev/null 2>&1 || true

echo ">>> 全部完成。新开的 zsh 终端会自动生效；当前已打开的终端请手动执行: source ~/.zshrc"
