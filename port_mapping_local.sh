#!/usr/bin/env bash
################################################################################
# 脚本名称: port_mapping_local.sh
# 功能描述: 建立 SSH 本地端口转发（Local Port Forwarding）
#
# 本地端口转发说明:
#   将本地机器的端口映射到远程服务器可访问的端口。
#   访问本地的 local_port 时，流量会通过 SSH 隧道转发到远程服务器的 remote_port。
#   适用场景：访问远程服务器上的服务（如数据库、Web服务等）
#
# 使用方法:
#   ./port_mapping_local.sh <remote_host> <remote_port> <local_port>
#
# 参数说明:
#   remote_host  - 远程 SSH 服务器地址（可以是主机名或 IP 地址）
#   remote_port  - 远程服务器上要转发的目标端口
#   local_port   - 本地机器上监听的端口
#
# 示例:
#   ./port_mapping_local.sh myserver 8080 9090
#   # 访问本地 9090 端口将被转发到 myserver 的 8080 端口
#
#   ./port_mapping_local.sh user@192.168.1.100 3306 3306
#   # 将远程 MySQL 端口映射到本地
################################################################################

#===============================================================================
# 用户自定义配置项
#===============================================================================

# 本地监听地址（0.0.0.0 表示监听所有网络接口，允许其他机器访问）
LOCAL_BIND_ADDRESS="0.0.0.0"

# 远程目标地址（127.0.0.1 表示远程服务器本地）
REMOTE_TARGET_ADDRESS="127.0.0.1"

#===============================================================================
# 主逻辑
#===============================================================================

# 检查参数数量
if [ $# -ne 3 ]; then
    echo "错误: 参数数量不正确"
    echo ""
    echo "使用方法: $0 <remote_host> <remote_port> <local_port>"
    echo ""
    echo "参数说明:"
    echo "  remote_host  - 远程 SSH 服务器地址"
    echo "  remote_port  - 远程服务器上要转发的目标端口"
    echo "  local_port   - 本地机器上监听的端口"
    echo ""
    echo "示例: $0 myserver 8080 9090"
    exit 1
fi

REMOTE_HOST="$1"
REMOTE_PORT="$2"
LOCAL_PORT="$3"

# 显示操作信息
echo "======================================"
echo "建立本地端口转发"
echo "======================================"
echo "远程主机: ${REMOTE_HOST}"
echo "映射规则: 本地 ${LOCAL_BIND_ADDRESS}:${LOCAL_PORT} -> 远程 ${REMOTE_TARGET_ADDRESS}:${REMOTE_PORT}"
echo ""
echo "提示: 按 Ctrl+C 终止端口转发"
echo "======================================"

# 执行 SSH 本地端口转发
ssh "${REMOTE_HOST}" -L "${LOCAL_BIND_ADDRESS}:${LOCAL_PORT}:${REMOTE_TARGET_ADDRESS}:${REMOTE_PORT}"

# 检查 SSH 退出状态
SSH_EXIT_CODE=$?
if [ ${SSH_EXIT_CODE} -ne 0 ]; then
    echo "错误: SSH 连接失败，退出码: ${SSH_EXIT_CODE}"
    exit ${SSH_EXIT_CODE}
fi
