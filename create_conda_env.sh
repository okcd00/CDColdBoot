#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: create_conda_env.sh
# 功能描述: 快速创建 Conda 虚拟环境，并自动添加 source activate 快捷别名
# =============================================================================
#
# 使用方法 (Usage):
#   ./create_conda_env.sh [环境名称]
#
# 参数说明:
#   环境名称  - 要创建的 Conda 环境名称（可选）
#   无参数    - 使用默认环境名称（见下方配置）
#
# 示例:
#   ./create_conda_env.sh myenv      # 创建名为 myenv 的环境
#   ./create_conda_env.sh            # 创建默认名称的环境
#
# 脚本功能:
#   1. 创建指定 Python 版本的 Conda 环境
#   2. 自动在 shell 配置文件中添加 'sa' 别名（source activate 的快捷方式）
#
# =============================================================================

# =============================================================================
# 用户自定义配置项（可根据需要修改）
# =============================================================================

# 默认环境名称（当不带参数运行时使用）
DEFAULT_ENV_NAME="myenv"

# Python 版本（创建环境时使用）
PYTHON_VERSION="3.10"

# Shell 配置文件路径（支持 .bashrc 或 .zshrc）
# 常用选项: ~/.bashrc, ~/.zshrc, ~/.bash_profile
SHELL_CONFIG_FILE="$HOME/.zshrc"

# 是否添加 'sa' 别名（true/false）
ADD_SA_ALIAS=true

# 'sa' 别名定义
SA_ALIAS="alias sa='source activate'"

# =============================================================================
# 脚本逻辑（一般无需修改）
# =============================================================================

# 检查 conda 命令是否存在
if ! command -v conda &> /dev/null; then
    echo "[错误] 未找到 conda 命令，请先安装 Anaconda 或 Miniconda"
    exit 1
fi

# 获取环境名称，如果未提供则使用默认值
env_name="${1:-$DEFAULT_ENV_NAME}"

echo "=========================================="
echo "创建 Conda 环境"
echo "=========================================="
echo "  环境名称: ${env_name}"
echo "  Python 版本: ${PYTHON_VERSION}"
echo "=========================================="
echo ""

# 创建 Conda 环境
conda create -n "$env_name" python="$PYTHON_VERSION" -y

if [ $? -eq 0 ]; then
    echo ""
    echo "[成功] Conda 环境 '${env_name}' 创建成功！"
    echo ""
    echo "使用以下命令激活环境:"
    echo "  conda activate ${env_name}"
else
    echo ""
    echo "[错误] Conda 环境创建失败"
    exit 1
fi

# 添加 'sa' 别名到 shell 配置文件
if [ "$ADD_SA_ALIAS" = true ]; then
    echo ""
    echo "----------------------------------------"
    echo "配置 'sa' 快捷别名..."
    echo "----------------------------------------"

    # 检查配置文件是否存在
    if [ ! -f "$SHELL_CONFIG_FILE" ]; then
        echo "[警告] 配置文件 ${SHELL_CONFIG_FILE} 不存在，将创建该文件"
        touch "$SHELL_CONFIG_FILE"
    fi

    # 检查别名是否已存在
    if grep -q "alias sa=" "$SHELL_CONFIG_FILE"; then
        echo "[信息] 别名 'sa' 已存在于 ${SHELL_CONFIG_FILE}，跳过添加"
    else
        # 添加别名到配置文件末尾
        echo "" >> "$SHELL_CONFIG_FILE"
        echo "# Conda source activate 快捷别名 (由 create_conda_env.sh 添加)" >> "$SHELL_CONFIG_FILE"
        echo "$SA_ALIAS" >> "$SHELL_CONFIG_FILE"
        echo "[成功] 已将 '${SA_ALIAS}' 添加到 ${SHELL_CONFIG_FILE}"
        echo ""
        echo "请运行以下命令使配置生效:"
        echo "  source ${SHELL_CONFIG_FILE}"
        echo ""
        echo "之后可以使用 'sa <环境名>' 快速激活环境，例如:"
        echo "  sa ${env_name}"
    fi
fi
