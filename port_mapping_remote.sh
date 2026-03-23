#!/usr/bin/env bash
################################################################################
# 脚本名称: port_mapping_remote.sh
# 功能描述: 建立 SSH 本地端口转发并在后台运行
#
# 功能说明:
#   与 port_mapping_local.sh 类似，但使用 -N -f 标志在后台运行。
#   -N: 不执行远程命令，仅用于端口转发
#   -f: 在认证成功后将 SSH 放入后台运行
#   适用场景：需要长期保持端口转发但不需要交互式 shell 的情况
#
# 使用方法:
#   ./port_mapping_remote.sh <remote_host> <remote_port> [local_port]
#
# 参数说明:
#   remote_host  - 远程 SSH 服务器地址（可以是主机名或 IP 地址）
#   remote_port  - 远程服务器上要转发的目标端口
#   local_port   - 本地机器上监听的端口（可选，默认与 remote_port 相同）
#
# 示例:
#   ./port_mapping_remote.sh myserver 8080
#   # 将远程 8080 端口映射到本地 8080 端口（后台运行）
#
#   ./port_mapping_remote.sh user@192.168.1.100 3306 13306
#   # 将远程 3306 端口映射到本地 13306 端口（后台运行）
#
# 停止端口转发:
#   使用 'ps aux | grep ssh' 找到对应进程，然后 kill 掉
################################################################################

#===============================================================================
# 用户自定义配置项
#===============================================================================

# 本地监听地址（127.0.0.1 表示仅本机可访问）
LOCAL_BIND_ADDRESS="127.0.0.1"

# 远程目标地址（127.0.0.1 表示远程服务器本地）
REMOTE_TARGET_ADDRESS="127.0.0.1"

#===============================================================================
# 主逻辑
#===============================================================================

# 检查参数数量
if [ $# -lt 2 ] || [ $# -gt 3 ]; then
    echo "错误: 参数数量不正确"
    echo ""
    echo "使用方法: $0 <remote_host> <remote_port> [local_port]"
    echo ""
    echo "参数说明:"
    echo "  remote_host  - 远程 SSH 服务器地址"
    echo "  remote_port  - 远程服务器上要转发的目标端口"
    echo "  local_port   - 本地监听端口（可选，默认与 remote_port 相同）"
    echo ""
    echo "示例:"
    echo "  $0 myserver 8080        # 本地 8080 -> 远程 8080"
    echo "  $0 myserver 3306 13306  # 本地 13306 -> 远程 3306"
    exit 1
fi

REMOTE_HOST="$1"
REMOTE_PORT="$2"

# 如果未指定本地端口，则使用与远程端口相同的端口
if [ $# -eq 2 ]; then
    LOCAL_PORT="${REMOTE_PORT}"
else
    LOCAL_PORT="$3"
fi

# 显示操作信息
echo "======================================"
echo "建立后台端口转发"
echo "======================================"
echo "远程主机: ${REMOTE_HOST}"
echo "映射规则: 本地 ${LOCAL_BIND_ADDRESS}:${LOCAL_PORT} -> 远程 ${REMOTE_TARGET_ADDRESS}:${REMOTE_PORT}"
echo ""
echo "SSH 选项:"
echo "  -N: 不执行远程命令，仅用于端口转发"
echo "  -f: 认证后在后台运行"
echo "======================================"

# 执行 SSH 本地端口转发（后台运行）
ssh "${REMOTE_HOST}" -N -f -L "${LOCAL_BIND_ADDRESS}:${LOCAL_PORT}:${REMOTE_TARGET_ADDRESS}:${REMOTE_PORT}"

# 检查 SSH 退出状态
SSH_EXIT_CODE=$?
if [ ${SSH_EXIT_CODE} -eq 0 ]; then
    echo ""
    echo "端口转发已在后台建立成功！"
    
    # 尝试获取后台进程 PID
    SSH_PID=$(pgrep -f "ssh.*-L.*${LOCAL_PORT}:${REMOTE_TARGET_ADDRESS}:${REMOTE_PORT}" | tail -1)
    if [ -n "${SSH_PID}" ]; then
        echo "后台进程 PID: ${SSH_PID}"
        echo ""
        echo "停止端口转发: kill ${SSH_PID}"
    else
        echo ""
        echo "停止端口转发: ps aux | grep 'ssh.*${LOCAL_PORT}' 找到 PID 后 kill"
    fi
else
    echo "错误: SSH 连接失败，退出码: ${SSH_EXIT_CODE}"
    exit ${SSH_EXIT_CODE}
fi
