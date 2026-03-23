#!/usr/bin/env bash
#
# ============================================================================
# 脚本名称: start_jupyterlab_server.sh
# 功能描述: 启用 JupyterLab 扩展并启动 JupyterLab 服务器
#           可选择仅启用扩展或同时启动服务器
#
# 使用方法 (Usage):
#   bash start_jupyterlab_server.sh [选项]
#
# 参数说明:
#   -e, --enable-only    仅启用 JupyterLab 扩展，不启动服务器
#   -p, --port <port>    指定服务器端口号 (默认: 8888)
#   -i, --ip <ip>        指定绑定的 IP 地址 (默认: 0.0.0.0)
#   -n, --no-browser     启动时不自动打开浏览器
#   -b, --background     在后台运行服务器
#   -h, --help           显示帮助信息
#
# 示例:
#   bash start_jupyterlab_server.sh                    # 启用扩展并启动服务器
#   bash start_jupyterlab_server.sh -e                 # 仅启用扩展
#   bash start_jupyterlab_server.sh -p 9999            # 指定端口启动
#   bash start_jupyterlab_server.sh -i 127.0.0.1 -n    # 本地访问，不开浏览器
#   bash start_jupyterlab_server.sh -b                 # 后台运行
#
# 依赖:
#   - jupyter: Jupyter 核心组件
#   - jupyterlab: JupyterLab 扩展
#
# 注意事项:
#   - 服务器默认绑定到所有网络接口 (0.0.0.0)，请注意安全性
#   - 如需远程访问，建议配置密码或 token 认证
# ============================================================================

# ========================== 用户自定义配置项 ==========================

# JupyterLab 服务器默认端口
DEFAULT_PORT="8888"

# JupyterLab 服务器绑定的 IP 地址
# "0.0.0.0" 表示所有接口，"127.0.0.1" 表示仅本地访问
DEFAULT_IP="0.0.0.0"

# 是否在启动时自动打开浏览器
DEFAULT_OPEN_BROWSER=true

# 工作目录（JupyterLab 启动时的根目录）
# 留空表示使用当前目录
NOTEBOOK_DIR=""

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

# 显示帮助信息
show_help() {
    echo "用法: bash start_jupyterlab_server.sh [选项]"
    echo ""
    echo "启用 JupyterLab 扩展并启动服务器"
    echo ""
    echo "选项:"
    echo "  -e, --enable-only    仅启用 JupyterLab 扩展，不启动服务器"
    echo "  -p, --port <port>    指定服务器端口号 (默认: $DEFAULT_PORT)"
    echo "  -i, --ip <ip>        指定绑定的 IP 地址 (默认: $DEFAULT_IP)"
    echo "  -n, --no-browser     启动时不自动打开浏览器"
    echo "  -b, --background     在后台运行服务器"
    echo "  -h, --help           显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  bash start_jupyterlab_server.sh            # 启用扩展并启动服务器"
    echo "  bash start_jupyterlab_server.sh -e         # 仅启用扩展"
    echo "  bash start_jupyterlab_server.sh -p 9999    # 指定端口启动"
}

# 初始化变量
PORT="$DEFAULT_PORT"
IP="$DEFAULT_IP"
ENABLE_ONLY=false
OPEN_BROWSER=$DEFAULT_OPEN_BROWSER
BACKGROUND=false

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -e|--enable-only)
            ENABLE_ONLY=true
            shift
            ;;
        -p|--port)
            PORT="$2"
            shift 2
            ;;
        -i|--ip)
            IP="$2"
            shift 2
            ;;
        -n|--no-browser)
            OPEN_BROWSER=false
            shift
            ;;
        -b|--background)
            BACKGROUND=true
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

# 检查 jupyter 是否安装
JUPYTER_PATH=$(which jupyter 2>/dev/null)
if [ -z "$JUPYTER_PATH" ]; then
    print_error "Jupyter 未找到，请先安装 Jupyter"
    print_info "安装命令:"
    print_info "  pip install jupyter jupyterlab"
    print_info "  # 或"
    print_info "  conda install jupyterlab"
    exit 1
fi

print_info "使用 Jupyter: $JUPYTER_PATH"

# 检查 jupyterlab 是否安装
if ! $JUPYTER_PATH labextension list &>/dev/null; then
    print_warn "JupyterLab 可能未正确安装"
fi

# 启用 JupyterLab 扩展
print_info "启用 JupyterLab 服务器扩展..."
if $JUPYTER_PATH serverextension enable --py jupyterlab --sys-prefix; then
    print_info "JupyterLab 扩展启用成功"
else
    print_error "JupyterLab 扩展启用失败"
    exit 1
fi

# 如果仅启用扩展，到此结束
if [ "$ENABLE_ONLY" = true ]; then
    print_info "========================================"
    print_info "JupyterLab 扩展已启用"
    print_info "如需启动服务器，请运行:"
    print_info "  jupyter lab"
    print_info "========================================"
    exit 0
fi

# 构建启动命令参数
LAB_ARGS="--port=$PORT --ip=$IP"

if [ "$OPEN_BROWSER" = false ]; then
    LAB_ARGS="$LAB_ARGS --no-browser"
fi

if [ -n "$NOTEBOOK_DIR" ]; then
    LAB_ARGS="$LAB_ARGS --notebook-dir=$NOTEBOOK_DIR"
fi

# 启动 JupyterLab 服务器
echo ""
print_info "========================================"
print_info "启动 JupyterLab 服务器"
print_info "端口: $PORT"
print_info "IP: $IP"
print_info "========================================"
echo ""

if [ "$BACKGROUND" = true ]; then
    print_info "在后台启动 JupyterLab..."
    nohup $JUPYTER_PATH lab $LAB_ARGS > jupyterlab.log 2>&1 &
    JUPYTER_PID=$!
    print_info "JupyterLab 已在后台启动 (PID: $JUPYTER_PID)"
    print_info "日志文件: $(pwd)/jupyterlab.log"
    print_info "停止服务器: kill $JUPYTER_PID"
else
    print_info "启动 JupyterLab (Ctrl+C 停止)..."
    $JUPYTER_PATH lab $LAB_ARGS
fi
