#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: show_gpu_loads.sh
# 功能描述: 以简洁的符号形式显示所有 GPU 的负载状态
# =============================================================================
#
# 使用方法 (Usage):
#   ./show_gpu_loads.sh [选项]
#
# 选项说明:
#   --color    使用彩色 Unicode 符号显示（需终端支持）
#   --help     显示帮助信息
#   (无参数)   使用纯文本符号显示
#
# 输出符号说明:
#   彩色模式:
#     ◌ (绿色) - 负载 <= 25%，空闲
#     ◔ (黄色) - 负载 26-50%，轻度使用
#     ◑ (黄色) - 负载 51-75%，中度使用
#     ◕ (红色) - 负载 76-90%，高度使用
#     ◍ (红色) - 负载 > 90%，满载
#
#   文本模式:
#     [O] - 空闲 (<= 25%)
#     [-] - 轻度使用 (26-50%)
#     [X] - 使用中 (> 50%)
#
# 示例:
#   ./show_gpu_loads.sh           # 文本模式输出如: [O][O][-][X]
#   ./show_gpu_loads.sh --color   # 彩色模式输出
#
# 依赖:
#   - gpustat (pip install gpustat)
#
# =============================================================================

# =============================================================================
# 用户自定义配置项
# =============================================================================

# 负载阈值配置（百分比）
THRESHOLD_LOW=25       # 低于此值显示为"空闲"
THRESHOLD_MEDIUM=50    # 低于此值显示为"轻度使用"
THRESHOLD_HIGH=75      # 低于此值显示为"中度使用"
THRESHOLD_CRITICAL=90  # 低于此值显示为"高度使用"，高于则为"满载"

# 彩色模式符号配置
COLOR_IDLE="\033[32m◌\033[0m"      # 绿色空心圆 - 空闲
COLOR_LOW="\033[33m◔\033[0m"       # 黄色 1/4 圆 - 轻度
COLOR_MEDIUM="\033[33m◑\033[0m"    # 黄色半圆 - 中度
COLOR_HIGH="\033[31m◕\033[0m"      # 红色 3/4 圆 - 高度
COLOR_CRITICAL="\033[31m◍\033[0m"  # 红色实心圆 - 满载

# 文本模式符号配置
TEXT_IDLE="[O]"       # 空闲
TEXT_LOW="[-]"        # 轻度
TEXT_MEDIUM="[X]"     # 中度
TEXT_HIGH="[X]"       # 高度
TEXT_CRITICAL="[X]"   # 满载

# =============================================================================
# 函数定义
# =============================================================================

# 显示帮助信息
show_help() {
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  --color    使用彩色 Unicode 符号显示"
    echo "  --help     显示此帮助信息"
    echo ""
    echo "符号说明 (彩色/文本):"
    echo "  ◌/[O] - 空闲 (<= ${THRESHOLD_LOW}%)"
    echo "  ◔/[-] - 轻度 (${THRESHOLD_LOW}-${THRESHOLD_MEDIUM}%)"
    echo "  ◑/[X] - 中度 (${THRESHOLD_MEDIUM}-${THRESHOLD_HIGH}%)"
    echo "  ◕/[X] - 高度 (${THRESHOLD_HIGH}-${THRESHOLD_CRITICAL}%)"
    echo "  ◍/[X] - 满载 (> ${THRESHOLD_CRITICAL}%)"
}

# 根据负载值获取对应的显示符号
# 参数: $1 - 负载百分比, $2 - 是否彩色模式 (1=彩色, 0=文本)
get_load_symbol() {
    local load=$1
    local with_color=$2

    if [ "$load" -gt "$THRESHOLD_CRITICAL" ]; then
        if [ "$with_color" -eq 1 ]; then
            echo "$COLOR_CRITICAL"
        else
            echo "$TEXT_CRITICAL"
        fi
    elif [ "$load" -gt "$THRESHOLD_HIGH" ]; then
        if [ "$with_color" -eq 1 ]; then
            echo "$COLOR_HIGH"
        else
            echo "$TEXT_HIGH"
        fi
    elif [ "$load" -gt "$THRESHOLD_MEDIUM" ]; then
        if [ "$with_color" -eq 1 ]; then
            echo "$COLOR_MEDIUM"
        else
            echo "$TEXT_MEDIUM"
        fi
    elif [ "$load" -gt "$THRESHOLD_LOW" ]; then
        if [ "$with_color" -eq 1 ]; then
            echo "$COLOR_LOW"
        else
            echo "$TEXT_LOW"
        fi
    else
        if [ "$with_color" -eq 1 ]; then
            echo "$COLOR_IDLE"
        else
            echo "$TEXT_IDLE"
        fi
    fi
}

# =============================================================================
# 主逻辑
# =============================================================================

# 解析命令行参数
with_color=0

if [ -n "$1" ]; then
    case "$1" in
        --color)
            with_color=1
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        *)
            echo "错误: 未知选项 '$1'"
            echo "使用 '$0 --help' 查看帮助信息"
            exit 1
            ;;
    esac
fi

# 检查 gpustat 是否安装
if ! command -v gpustat &> /dev/null; then
    echo "错误: gpustat 未安装"
    echo "请使用以下命令安装: pip install gpustat"
    exit 1
fi

# 构建负载状态字符串
loads_str=""

for num in $(gpustat | awk '{print $8}'); do
    # 跳过非数字（如表头）
    if ! [[ "$num" =~ ^[0-9]+$ ]]; then
        continue
    fi
    symbol=$(get_load_symbol "$num" "$with_color")
    loads_str="${loads_str}${symbol}"
done

# 输出结果（使用 -e 确保颜色转义码正确显示）
echo -e "$loads_str"
