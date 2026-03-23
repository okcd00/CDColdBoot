#!/usr/bin/env bash
################################################################################
# 脚本名称: kill_processes.sh
# 功能描述: 根据关键字查找并杀死匹配的进程
#
# 功能说明:
#   通过进程名或命令行关键字查找进程，默认先显示匹配的进程列表供确认，
#   确认后再执行杀死操作。支持强制模式跳过确认直接杀死。
#
# 使用方法:
#   ./kill_processes.sh <keyword>           # 预览模式：先显示再确认
#   ./kill_processes.sh -f <keyword>        # 强制模式：直接杀死
#   ./kill_processes.sh --force <keyword>   # 强制模式：直接杀死
#
# 参数说明:
#   keyword  - 用于匹配进程的关键字（进程名或命令行参数的一部分）
#   -f, --force  - 强制模式，跳过确认直接杀死匹配的进程
#
# 示例:
#   ./kill_processes.sh python
#   # 显示所有包含 "python" 的进程，确认后杀死
#
#   ./kill_processes.sh -f jupyter
#   # 直接杀死所有包含 "jupyter" 的进程
#
# 注意事项:
#   - 使用 kill -9 强制终止进程，进程无法进行清理操作
#   - 请谨慎使用，确保不会误杀重要进程
################################################################################

#===============================================================================
# 用户自定义配置项
#===============================================================================

# kill 信号（9 为 SIGKILL 强制终止，15 为 SIGTERM 优雅终止）
KILL_SIGNAL=9

#===============================================================================
# 函数定义
#===============================================================================

# 显示使用帮助
show_usage() {
    echo "使用方法: $0 [-f|--force] <keyword>"
    echo ""
    echo "参数说明:"
    echo "  keyword      - 用于匹配进程的关键字"
    echo "  -f, --force  - 强制模式，跳过确认直接杀死"
    echo ""
    echo "示例:"
    echo "  $0 python        # 预览并确认后杀死"
    echo "  $0 -f jupyter    # 直接杀死"
}

# 获取匹配的进程列表（排除 grep 和当前脚本自身）
get_matching_processes() {
    local keyword="$1"
    # 使用 awk 提取 PID（第二列），比 cut -c 更可靠
    ps -ef | grep "${keyword}" | grep -v "grep" | grep -v "$0"
}

# 获取匹配进程的 PID 列表
get_pids() {
    local keyword="$1"
    get_matching_processes "${keyword}" | awk '{print $2}'
}

#===============================================================================
# 主逻辑
#===============================================================================

# 解析参数
FORCE_MODE=false
KEYWORD=""

if [ $# -eq 0 ]; then
    echo "错误: 缺少关键字参数"
    echo ""
    show_usage
    exit 1
fi

# 解析选项
while [ $# -gt 0 ]; do
    case "$1" in
        -f|--force)
            FORCE_MODE=true
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        -*)
            echo "错误: 未知选项 '$1'"
            echo ""
            show_usage
            exit 1
            ;;
        *)
            if [ -z "${KEYWORD}" ]; then
                KEYWORD="$1"
            else
                echo "错误: 只能指定一个关键字"
                echo ""
                show_usage
                exit 1
            fi
            shift
            ;;
    esac
done

# 检查关键字是否提供
if [ -z "${KEYWORD}" ]; then
    echo "错误: 缺少关键字参数"
    echo ""
    show_usage
    exit 1
fi

# 获取匹配的进程
PROCESSES=$(get_matching_processes "${KEYWORD}")

# 检查是否找到匹配的进程
if [ -z "${PROCESSES}" ]; then
    echo "未找到匹配 '${KEYWORD}' 的进程"
    exit 0
fi

# 获取 PID 列表
PIDS=$(get_pids "${KEYWORD}")
PID_COUNT=$(echo "${PIDS}" | wc -l | tr -d ' ')

# 显示匹配的进程
echo "======================================"
echo "匹配 '${KEYWORD}' 的进程（共 ${PID_COUNT} 个）:"
echo "======================================"
echo "${PROCESSES}"
echo "======================================"
echo ""

# 根据模式决定是否需要确认
if [ "${FORCE_MODE}" = true ]; then
    # 强制模式，直接杀死
    echo "强制模式: 正在杀死进程..."
else
    # 预览模式，需要确认
    echo -n "确认要杀死以上 ${PID_COUNT} 个进程吗？[y/N]: "
    read -r CONFIRM
    
    if [ "${CONFIRM}" != "y" ] && [ "${CONFIRM}" != "Y" ]; then
        echo "已取消操作"
        exit 0
    fi
fi

# 执行杀死操作
KILLED_COUNT=0
FAILED_COUNT=0

for pid in ${PIDS}; do
    if kill -${KILL_SIGNAL} "${pid}" 2>/dev/null; then
        echo "已杀死进程: ${pid}"
        KILLED_COUNT=$((KILLED_COUNT + 1))
    else
        echo "无法杀死进程: ${pid}（可能已结束或权限不足）"
        FAILED_COUNT=$((FAILED_COUNT + 1))
    fi
done

# 显示结果统计
echo ""
echo "======================================"
echo "操作完成"
echo "  成功杀死: ${KILLED_COUNT} 个进程"
if [ ${FAILED_COUNT} -gt 0 ]; then
    echo "  杀死失败: ${FAILED_COUNT} 个进程"
fi
echo "======================================"
