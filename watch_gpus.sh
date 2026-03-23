#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: watch_gpus.sh
# 功能描述: 实时监控 GPU 状态，自动刷新显示
# =============================================================================
#
# 使用方法 (Usage):
#   ./watch_gpus.sh [刷新间隔]
#
# 参数说明:
#   刷新间隔    可选，刷新间隔秒数，默认为 1 秒
#
# 示例:
#   ./watch_gpus.sh       # 使用默认 1 秒刷新间隔
#   ./watch_gpus.sh 2     # 设置 2 秒刷新间隔
#   ./watch_gpus.sh 0.5   # 设置 0.5 秒刷新间隔
#
# 显示信息:
#   - GPU 编号和名称
#   - 显存使用情况
#   - GPU 利用率
#   - 运行中的进程
#
# 快捷键:
#   Ctrl+C    退出监控
#
# 依赖:
#   - watch (通常预装在 Linux 系统中)
#   - gpustat (pip install gpustat)
#
# =============================================================================

# =============================================================================
# 用户自定义配置项
# =============================================================================

# 默认刷新间隔（秒）
DEFAULT_REFRESH_INTERVAL=1

# gpustat 显示选项
# -p: 显示进程 ID
# -u: 显示用户名
# -P: 显示进程名
# --color: 彩色输出
GPUSTAT_OPTIONS="-puP --color"

# =============================================================================
# 主逻辑
# =============================================================================

# 获取刷新间隔：优先使用参数，否则使用默认值
refresh_interval="${1:-$DEFAULT_REFRESH_INTERVAL}"

# 检查 watch 命令是否可用
if ! command -v watch &> /dev/null; then
    echo "错误: watch 命令不可用"
    echo "请安装 procps 包: sudo apt install procps (Debian/Ubuntu)"
    echo "                  sudo yum install procps-ng (CentOS/RHEL)"
    echo "                  brew install watch (macOS)"
    exit 1
fi

# 检查 gpustat 是否安装
if ! command -v gpustat &> /dev/null; then
    echo "错误: gpustat 未安装"
    echo "请使用以下命令安装: pip install gpustat"
    exit 1
fi

# 启动实时监控
echo "正在启动 GPU 监控 (刷新间隔: ${refresh_interval}秒)..."
echo "按 Ctrl+C 退出"
echo ""

watch -n"${refresh_interval}" --color "gpustat ${GPUSTAT_OPTIONS}"
