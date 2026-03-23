#!/usr/bin/env bash
#
# ============================================================================
# 脚本名称: add_current_python_kernel.sh
# 功能描述: 将当前 Python 环境注册为 Jupyter kernel，使其可在 Jupyter Notebook/Lab 中使用
#
# 使用方法 (Usage):
#   bash add_current_python_kernel.sh [kernel_name] [display_name]
#
# 参数说明:
#   kernel_name    (可选) Jupyter kernel 的名称标识符，用于内部识别
#                  默认: 使用当前 conda 环境名或 "python3"
#   display_name   (可选) 在 Jupyter 界面中显示的名称
#                  默认: 与 kernel_name 相同
#
# 示例:
#   bash add_current_python_kernel.sh                    # 使用默认名称
#   bash add_current_python_kernel.sh myenv              # 指定 kernel 名称
#   bash add_current_python_kernel.sh myenv "My Python"  # 指定名称和显示名称
#
# 依赖:
#   - Python: 需要已安装并在 PATH 中
#   - ipykernel: Python 包，如未安装会提示安装命令
#
# 注意事项:
#   - 使用 --user 标志进行用户级安装，无需管理员权限
#   - 建议在目标 conda/virtualenv 环境激活后运行此脚本
# ============================================================================

# ========================== 用户自定义配置项 ==========================

# 默认 kernel 名称（当未提供参数且无法检测环境名时使用）
DEFAULT_KERNEL_NAME="python3"

# 默认显示名称（在 Jupyter 界面中显示）
DEFAULT_DISPLAY_NAME=""

# 是否使用 --user 标志（用户级安装，推荐）
USE_USER_INSTALL=true

# ========================== 脚本逻辑开始 ==========================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# 打印信息函数
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查 Python 是否安装
PYTHON_PATH=$(which python 2>/dev/null)
if [ -z "$PYTHON_PATH" ]; then
    print_error "Python 未找到，请确保 Python 已安装并在 PATH 中"
    exit 1
fi

print_info "使用 Python: $PYTHON_PATH"
print_info "Python 版本: $($PYTHON_PATH --version 2>&1)"

# 检查 ipykernel 是否已安装
if ! $PYTHON_PATH -c "import ipykernel" 2>/dev/null; then
    print_error "ipykernel 模块未安装"
    print_info "请先安装 ipykernel:"
    print_info "  pip install ipykernel"
    print_info "  # 或"
    print_info "  conda install ipykernel"
    exit 1
fi

# 确定 kernel 名称
if [ -n "$1" ]; then
    KERNEL_NAME="$1"
else
    # 尝试获取当前 conda 环境名
    if [ -n "$CONDA_DEFAULT_ENV" ]; then
        KERNEL_NAME="$CONDA_DEFAULT_ENV"
        print_info "检测到 conda 环境: $KERNEL_NAME"
    else
        KERNEL_NAME="$DEFAULT_KERNEL_NAME"
    fi
fi

# 确定显示名称
if [ -n "$2" ]; then
    DISPLAY_NAME="$2"
elif [ -n "$DEFAULT_DISPLAY_NAME" ]; then
    DISPLAY_NAME="$DEFAULT_DISPLAY_NAME"
else
    DISPLAY_NAME="$KERNEL_NAME"
fi

# 构建命令数组
cmd=("$PYTHON_PATH" -m ipykernel install --name "$KERNEL_NAME" --display-name "$DISPLAY_NAME")
if [ "$USE_USER_INSTALL" = true ]; then
    cmd+=(--user)
fi

# 执行安装
print_info "正在注册 Jupyter kernel..."
print_info "Kernel 名称: $KERNEL_NAME"
print_info "显示名称: $DISPLAY_NAME"

# 直接执行命令数组
if "${cmd[@]}"; then
    echo ""
    print_info "========================================"
    print_info "Jupyter kernel 注册成功！"
    print_info "Kernel 名称: $KERNEL_NAME"
    print_info "显示名称: $DISPLAY_NAME"
    print_info ""
    print_info "你现在可以在 Jupyter Notebook/Lab 中选择此 kernel"
    print_info ""
    print_info "查看所有已安装的 kernel:"
    print_info "  jupyter kernelspec list"
    print_info "========================================"
else
    print_error "Jupyter kernel 注册失败"
    exit 1
fi
