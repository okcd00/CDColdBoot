#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: change_conda_source.sh
# 功能描述: 切换 Conda 镜像源，支持多个国内镜像站点
# =============================================================================
#
# 使用方法 (Usage):
#   ./change_conda_source.sh [镜像源名称]
#
# 参数说明:
#   tuna | tsinghua  - 清华大学镜像源（两者等效）
#   ustc             - 中国科学技术大学镜像源
#   aliyun           - 阿里云镜像源
#   none             - 恢复官方源（清除所有镜像配置）
#   show             - 显示当前 Conda 配置
#   无参数           - 使用默认镜像源（见下方配置）
#
# 示例:
#   ./change_conda_source.sh tuna      # 切换到清华镜像
#   ./change_conda_source.sh ustc      # 切换到中科大镜像
#   ./change_conda_source.sh none      # 恢复官方源
#   ./change_conda_source.sh show      # 查看当前配置
#   ./change_conda_source.sh           # 使用默认镜像源
#
# =============================================================================

# =============================================================================
# 用户自定义配置项（可根据需要修改）
# =============================================================================

# 默认镜像源（当不带参数运行时使用），可选值: tuna, ustc, aliyun
DEFAULT_MIRROR="ustc"

# 清华大学镜像源地址
TUNA_MIRROR_FREE="https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/free/"
TUNA_MIRROR_MAIN="https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main/"

# 中国科学技术大学镜像源地址
USTC_MIRROR_FREE="https://mirrors.ustc.edu.cn/anaconda/pkgs/free/"
USTC_MIRROR_MAIN="https://mirrors.ustc.edu.cn/anaconda/pkgs/main/"

# 阿里云镜像源地址
ALIYUN_MIRROR_FREE="https://mirrors.aliyun.com/anaconda/pkgs/free/"
ALIYUN_MIRROR_MAIN="https://mirrors.aliyun.com/anaconda/pkgs/main/"

# =============================================================================
# 脚本逻辑（一般无需修改）
# =============================================================================

# 检查 conda 命令是否存在
if ! command -v conda &> /dev/null; then
    echo "[错误] 未找到 conda 命令，请先安装 Anaconda 或 Miniconda"
    exit 1
fi

# 设置镜像源的函数
set_mirror() {
    local mirror_free="$1"
    local mirror_main="$2"
    local mirror_name="$3"

    # 先清除现有的 channels 配置
    conda config --remove-key channels 2>/dev/null

    # 添加新的镜像源
    conda config --add channels "$mirror_free"
    conda config --add channels "$mirror_main"
    conda config --set show_channel_urls yes

    echo "[成功] 已切换到 ${mirror_name} 镜像源"
    echo "  - ${mirror_free}"
    echo "  - ${mirror_main}"
}

# 获取镜像参数，如果未提供则使用默认值
mirror="${1:-$DEFAULT_MIRROR}"

case "$mirror" in
    tuna|tsinghua)
        set_mirror "$TUNA_MIRROR_FREE" "$TUNA_MIRROR_MAIN" "清华大学 (TUNA)"
        ;;
    ustc)
        set_mirror "$USTC_MIRROR_FREE" "$USTC_MIRROR_MAIN" "中国科学技术大学 (USTC)"
        ;;
    aliyun)
        set_mirror "$ALIYUN_MIRROR_FREE" "$ALIYUN_MIRROR_MAIN" "阿里云 (Aliyun)"
        ;;
    none)
        conda config --remove-key channels 2>/dev/null
        conda config --set show_channel_urls no
        echo "[成功] 已恢复官方源（清除所有镜像配置）"
        ;;
    show)
        echo "当前 Conda 配置:"
        echo "----------------------------------------"
        conda config --show channels
        conda config --show show_channel_urls
        ;;
    *)
        echo "[错误] 无效参数: $mirror"
        echo "可用选项: tuna | tsinghua | ustc | aliyun | none | show"
        exit 1
        ;;
esac
