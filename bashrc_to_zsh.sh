#!/usr/bin/env bash
#
# ============================================================================
# 脚本名称: bashrc_to_zsh.sh
# 功能描述: 将 .bash_profile 或 .bashrc 中的配置（环境变量、alias 等）迁移到 .zshrc
#           适用于从 bash 切换到 zsh 的用户
#
# 使用方法 (Usage):
#   bash bashrc_to_zsh.sh [选项]
#
# 参数说明:
#   -s, --source <file>   指定源配置文件路径 (默认: ~/.bash_profile)
#   -t, --target <file>   指定目标配置文件路径 (默认: ~/.zshrc)
#   -y, --yes             跳过确认提示，直接执行
#   -h, --help            显示帮助信息
#
# 示例:
#   bash bashrc_to_zsh.sh                          # 使用默认配置迁移
#   bash bashrc_to_zsh.sh -s ~/.bashrc             # 从 .bashrc 迁移
#   bash bashrc_to_zsh.sh -s ~/.bashrc -t ~/.zshrc # 指定源和目标文件
#   bash bashrc_to_zsh.sh -y                       # 跳过确认直接执行
#
# 注意事项:
#   - 脚本会自动备份目标文件
#   - 迁移内容会追加到目标文件末尾，不会覆盖原有内容
#   - 建议迁移后手动检查目标文件，删除重复或冲突的配置
# ============================================================================

# ========================== 用户自定义配置项 ==========================

# 默认源配置文件路径（bash 配置文件）
DEFAULT_SOURCE_FILE="$HOME/.bash_profile"

# 备选源配置文件路径（如果默认文件不存在）
FALLBACK_SOURCE_FILE="$HOME/.bashrc"

# 默认目标配置文件路径（zsh 配置文件）
DEFAULT_TARGET_FILE="$HOME/.zshrc"

# 备份文件后缀格式
BACKUP_SUFFIX=".backup.$(date +%Y%m%d_%H%M%S)"

# ========================== 脚本逻辑开始 ==========================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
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

print_header() {
    echo -e "${BLUE}$1${NC}"
}

# 显示帮助信息
show_help() {
    echo "用法: bash bashrc_to_zsh.sh [选项]"
    echo ""
    echo "将 bash 配置文件中的内容迁移到 zsh 配置文件"
    echo ""
    echo "选项:"
    echo "  -s, --source <file>   指定源配置文件路径 (默认: ~/.bash_profile)"
    echo "  -t, --target <file>   指定目标配置文件路径 (默认: ~/.zshrc)"
    echo "  -y, --yes             跳过确认提示，直接执行"
    echo "  -h, --help            显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  bash bashrc_to_zsh.sh                    # 使用默认配置"
    echo "  bash bashrc_to_zsh.sh -s ~/.bashrc       # 从 .bashrc 迁移"
    echo "  bash bashrc_to_zsh.sh -y                 # 跳过确认直接执行"
}

# 初始化变量
SOURCE_FILE="$DEFAULT_SOURCE_FILE"
TARGET_FILE="$DEFAULT_TARGET_FILE"
AUTO_CONFIRM=false

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--source)
            SOURCE_FILE="$2"
            shift 2
            ;;
        -t|--target)
            TARGET_FILE="$2"
            shift 2
            ;;
        -y|--yes)
            AUTO_CONFIRM=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            print_error "未知选项: $1"
            show_help
            exit 1
            ;;
    esac
done

# 检查源文件是否存在
if [ ! -f "$SOURCE_FILE" ]; then
    print_warn "源文件 $SOURCE_FILE 不存在"
    if [ -f "$FALLBACK_SOURCE_FILE" ]; then
        print_info "尝试使用备选文件: $FALLBACK_SOURCE_FILE"
        SOURCE_FILE="$FALLBACK_SOURCE_FILE"
    else
        print_error "找不到可用的 bash 配置文件"
        exit 1
    fi
fi

# 检查源文件是否为空
if [ ! -s "$SOURCE_FILE" ]; then
    print_error "源文件 $SOURCE_FILE 为空，没有内容需要迁移"
    exit 1
fi

# 显示将要迁移的内容
print_header "========================================"
print_header "       Bash to Zsh 配置迁移工具"
print_header "========================================"
echo ""
print_info "源文件: $SOURCE_FILE"
print_info "目标文件: $TARGET_FILE"
echo ""
print_header "======== 将要迁移的内容 ========"
echo ""
cat "$SOURCE_FILE"
echo ""
print_header "================================"
echo ""

# 确认是否继续
if [ "$AUTO_CONFIRM" != "true" ]; then
    read -p "是否将以上内容追加到 $TARGET_FILE? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        print_info "操作已取消"
        exit 0
    fi
fi

# 备份目标文件（如果存在）
if [ -f "$TARGET_FILE" ]; then
    BACKUP_FILE="${TARGET_FILE}${BACKUP_SUFFIX}"
    print_info "备份目标文件到: $BACKUP_FILE"
    if cp "$TARGET_FILE" "$BACKUP_FILE"; then
        print_info "备份成功"
    else
        print_error "备份失败，操作中止"
        exit 1
    fi
else
    print_warn "目标文件 $TARGET_FILE 不存在，将创建新文件"
    touch "$TARGET_FILE"
fi

# 追加内容到目标文件
print_info "正在迁移配置..."

{
    echo ""
    echo "# ============================================"
    echo "# 以下内容从 $SOURCE_FILE 迁移"
    echo "# 迁移时间: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "# ============================================"
    echo ""
    cat "$SOURCE_FILE"
    echo ""
} >> "$TARGET_FILE"

if [ $? -eq 0 ]; then
    print_info "========================================"
    print_info "迁移完成！"
    print_info "请执行以下命令使配置生效："
    print_info "  source $TARGET_FILE"
    print_info ""
    print_info "建议："
    print_info "  1. 检查 $TARGET_FILE 中是否有重复配置"
    print_info "  2. 删除 bash 特有的不兼容语法"
    print_info "  3. 如需恢复，备份文件位于: ${BACKUP_FILE:-无}"
    print_info "========================================"
else
    print_error "迁移失败"
    exit 1
fi
