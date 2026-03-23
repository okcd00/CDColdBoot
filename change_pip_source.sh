#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: change_pip_source.sh
# 功能描述: 切换 pip 镜像源，支持多个国内镜像站点
# =============================================================================
#
# 使用方法 (Usage):
#   ./change_pip_source.sh [镜像源名称]
#
# 参数说明:
#   tuna | tsinghua  - 清华大学镜像源（两者等效）
#   ustc             - 中国科学技术大学镜像源
#   aliyun           - 阿里云镜像源
#   douban           - 豆瓣镜像源
#   none             - 恢复官方源（清除镜像配置）
#   show             - 显示当前 pip 配置
#   无参数           - 使用默认镜像源（见下方配置）
#
# 示例:
#   ./change_pip_source.sh tuna      # 切换到清华镜像
#   ./change_pip_source.sh ustc      # 切换到中科大镜像
#   ./change_pip_source.sh none      # 恢复官方源
#   ./change_pip_source.sh show      # 查看当前配置
#   ./change_pip_source.sh           # 使用默认镜像源
#
# =============================================================================

# =============================================================================
# 用户自定义配置项（可根据需要修改）
# =============================================================================

# 默认镜像源（当不带参数运行时使用），可选值: tuna, ustc, aliyun, douban
DEFAULT_MIRROR="ustc"

# 清华大学镜像源
TUNA_URL="https://pypi.tuna.tsinghua.edu.cn/simple/"
TUNA_HOST="pypi.tuna.tsinghua.edu.cn"

# 中国科学技术大学镜像源
USTC_URL="https://pypi.mirrors.ustc.edu.cn/simple/"
USTC_HOST="pypi.mirrors.ustc.edu.cn"

# 阿里云镜像源
ALIYUN_URL="https://mirrors.aliyun.com/pypi/simple/"
ALIYUN_HOST="mirrors.aliyun.com"

# 豆瓣镜像源
DOUBAN_URL="https://pypi.douban.com/simple/"
DOUBAN_HOST="pypi.douban.com"

# =============================================================================
# 脚本逻辑（一般无需修改）
# =============================================================================

# 检查 pip 命令是否存在
if ! command -v pip &> /dev/null; then
    echo "[错误] 未找到 pip 命令，请先安装 Python 和 pip"
    exit 1
fi

# 设置镜像源的函数
set_mirror() {
    local url="$1"
    local host="$2"
    local name="$3"

    pip config set global.index-url "$url"
    pip config set global.trusted-host "$host"

    if [ $? -eq 0 ]; then
        echo "[成功] 已切换到 ${name} 镜像源"
        echo "  - index-url: ${url}"
        echo "  - trusted-host: ${host}"
    else
        echo "[错误] 切换镜像源失败"
        exit 1
    fi
}

# 获取镜像参数，如果未提供则使用默认值
mirror="${1:-$DEFAULT_MIRROR}"

case "$mirror" in
    tuna|tsinghua)
        set_mirror "$TUNA_URL" "$TUNA_HOST" "清华大学 (TUNA)"
        ;;
    ustc)
        set_mirror "$USTC_URL" "$USTC_HOST" "中国科学技术大学 (USTC)"
        ;;
    aliyun)
        set_mirror "$ALIYUN_URL" "$ALIYUN_HOST" "阿里云 (Aliyun)"
        ;;
    douban)
        set_mirror "$DOUBAN_URL" "$DOUBAN_HOST" "豆瓣 (Douban)"
        ;;
    none)
        pip config unset global.index-url 2>/dev/null
        pip config unset global.trusted-host 2>/dev/null
        echo "[成功] 已恢复官方源（清除镜像配置）"
        ;;
    show)
        echo "当前 pip 配置:"
        echo "----------------------------------------"
        pip config list
        ;;
    *)
        echo "[错误] 无效参数: $mirror"
        echo "可用选项: tuna | tsinghua | ustc | aliyun | douban | none | show"
        exit 1
        ;;
esac
