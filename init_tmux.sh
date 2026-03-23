#!/usr/bin/env bash
#
# ============================================================================
# 脚本名称: init_tmux.sh
# 功能描述: 初始化 tmux 环境，包括克隆配置仓库、安装 TPM 插件管理器，并添加快捷别名
#
# 使用方法 (Usage):
#   bash init_tmux.sh
#
# 参数说明:
#   无参数
#
# 示例:
#   bash init_tmux.sh    # 执行完整的 tmux 环境初始化
#
# 依赖:
#   - git: 用于克隆配置仓库
#   - tmux: 终端复用器
#
# 注意事项:
#   - 脚本会在 HOME 目录下创建 .tmux 文件夹
#   - 如果已存在 .tmux 目录，将跳过安装步骤
#   - 别名会添加到指定的 shell 配置文件中
# ============================================================================

# ========================== 用户自定义配置项 ==========================

# tmux 配置仓库 URL
TMUX_REPO_URL="https://gitee.com/okcd00/tmux.git"

# TPM (Tmux Plugin Manager) 仓库 URL
TPM_REPO_URL="https://gitee.com/okcd00/tpm.git"

# tmux session 名称（用于别名）
TMUX_SESSION_NAME="chendian"

# shell 配置文件路径（别名将添加到此文件）
SHELL_CONFIG_FILE="$HOME/.bashrc"

# tmux 安装目录（相对于 HOME）
TMUX_DIR="$HOME/.tmux"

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

# 检查 git 是否安装
if ! command -v git &> /dev/null; then
    print_error "git 未安装，请先安装 git"
    exit 1
fi

# 切换到 HOME 目录
cd "$HOME" || {
    print_error "无法切换到 HOME 目录"
    exit 1
}

# 检查是否已安装 tmux 配置
if [ -d "$TMUX_DIR" ]; then
    print_warn "tmux 配置目录 $TMUX_DIR 已存在"
    read -p "是否要重新安装？这将删除现有配置 (y/N): " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        print_info "删除现有配置..."
        rm -rf "$TMUX_DIR"
    else
        print_info "跳过 tmux 配置安装"
        SKIP_TMUX_INSTALL=true
    fi
fi

# 安装 tmux 配置
if [ "$SKIP_TMUX_INSTALL" != "true" ]; then
    print_info "克隆 tmux 配置仓库..."
    if git clone "$TMUX_REPO_URL" tmux; then
        mv ./tmux "$TMUX_DIR"
        print_info "tmux 配置仓库克隆成功"
    else
        print_error "tmux 配置仓库克隆失败"
        exit 1
    fi

    # 创建 plugins 目录
    mkdir -p "$TMUX_DIR/plugins"

    # 克隆 TPM 插件管理器
    print_info "克隆 TPM 插件管理器..."
    if git clone "$TPM_REPO_URL" "$TMUX_DIR/plugins/tpm"; then
        print_info "TPM 安装成功"
    else
        print_error "TPM 克隆失败"
        exit 1
    fi

    # 创建符号链接
    print_info "创建配置文件符号链接..."
    ln -s -f "$TMUX_DIR/.tmux.conf" "$HOME/.tmux.conf"

    # 复制本地配置文件
    if [ -f "$TMUX_DIR/.tmux.conf.local" ]; then
        cp "$TMUX_DIR/.tmux.conf.local" "$HOME/.tmux.conf.local"
        print_info "本地配置文件已复制"
    fi
fi

# 添加 tmux 别名到 shell 配置文件
ALIAS_STR="alias tm='tmux a -t $TMUX_SESSION_NAME'"

if [ ! -f "$SHELL_CONFIG_FILE" ]; then
    print_warn "shell 配置文件 $SHELL_CONFIG_FILE 不存在，将创建新文件"
    touch "$SHELL_CONFIG_FILE"
fi

if grep -q "alias tm=" "$SHELL_CONFIG_FILE"; then
    print_warn "别名 'tm' 已存在于 $SHELL_CONFIG_FILE 中"
else
    print_info "添加 tmux 别名到 $SHELL_CONFIG_FILE ..."
    echo "" >> "$SHELL_CONFIG_FILE"
    echo "# tmux 快捷别名 (由 init_tmux.sh 添加)" >> "$SHELL_CONFIG_FILE"
    echo "$ALIAS_STR" >> "$SHELL_CONFIG_FILE"
    print_info "别名添加成功: $ALIAS_STR"
fi

print_info "========================================"
print_info "tmux 环境初始化完成！"
print_info "请执行以下命令使配置生效："
print_info "  source $SHELL_CONFIG_FILE"
print_info "然后可以使用 'tm' 命令快速连接到 tmux session"
print_info "========================================"
