#!/bin/sh
#
# uninstall_mitos.sh — 卸载 mitos（Linux/macOS）
#
# 说明：仅删除安装器创建的程序文件：
#   - ~/.local/bin/ms        （符号链接）
#   - ~/.local/share/mitos   （程序目录）
# 配置和个人词典保留在 Mitos 配置/状态目录中，不受影响。
#
# 用法：
#   ./uninstall_mitos.sh        # 交互式，删除前确认
#   ./uninstall_mitos.sh -y     # 跳过确认，直接卸载
#
set -eu

BIN_LINK="$HOME/.local/bin/ms"
APP_DIR="$HOME/.local/share/mitos"

if [ "${1:-}" = "-y" ]; then
    ASSUME_YES=1
else
    ASSUME_YES=0
fi

confirm() {
    # 非交互（-y）直接通过；否则等待用户输入 y
    [ "$ASSUME_YES" = "1" ] && return 0
    printf '%s [y/N] ' "$1"
    read -r answer || return 1
    [ "$answer" = "y" ] || [ "$answer" = "Y" ]
}

if command -v ms >/dev/null 2>&1; then
    echo ">>> 当前 ms 命令位置: $(command -v ms)"
else
    echo ">>> 未检测到 ms 命令（可能已卸载，继续清理残留）。"
fi

# 1) 删除 ~/.local/bin/ms 符号链接
if [ -L "$BIN_LINK" ] || [ -e "$BIN_LINK" ]; then
    if confirm "删除 $BIN_LINK ?"; then
        rm -f "$BIN_LINK"
        echo ">>> 已删除: $BIN_LINK"
    else
        echo ">>> 跳过: $BIN_LINK"
    fi
else
    echo ">>> 不存在，跳过: $BIN_LINK"
fi

# 2) 删除 ~/.local/share/mitos 程序目录
if [ -d "$APP_DIR" ]; then
    if confirm "删除目录 $APP_DIR ?"; then
        rm -rf "$APP_DIR"
        echo ">>> 已删除: $APP_DIR"
    else
        echo ">>> 跳过: $APP_DIR"
    fi
else
    echo ">>> 不存在，跳过: $APP_DIR"
fi

echo ">>> 卸载完成。"
echo ">>> 配置和个人词典保留在 Mitos 配置/状态目录中，未做改动。"
echo ">>> 注意：当前已打开的终端中 ms 可能仍可用（shell 命令缓存），执行 'hash -r' 或重开终端即可。"