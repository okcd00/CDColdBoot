#!/usr/bin/env bash

# =============================================================================
# 脚本名称: fix_git_fatal_ssl_connect.sh
# 功能描述: 修复 Git 在网络不稳定环境下的 SSL 连接问题和超时问题
# 
# 使用方法:
#   bash fix_git_fatal_ssl_connect.sh
#
# 参数说明:
#   无参数，直接运行即可
#
# 示例:
#   bash fix_git_fatal_ssl_connect.sh
#
# 适用场景:
#   - Git clone/push/pull 时出现 "SSL connect error" 错误
#   - 网络不稳定导致 Git 操作超时
#   - 大文件推送失败
#
# 注意事项:
#   ⚠️ 禁用 SSL 验证会降低安全性，存在中间人攻击风险
#   建议仅在可信网络环境（如内网）中使用
#
# 恢复/撤销方法:
#   git config --global --unset http.sslVerify
#   git config --global --unset remote.origin.proxy
#   git config --global --unset http.lowSpeedLimit
#   git config --global --unset http.lowSpeedTime
#   git config --global --unset http.postBuffer
# =============================================================================

# -----------------------------------------------------------------------------
# 用户自定义配置项（请根据实际情况修改）
# -----------------------------------------------------------------------------

# 是否禁用 SSL 证书验证（true=禁用，false=启用）
SSL_VERIFY="false"

# 代理设置（空字符串表示不使用代理）
REMOTE_PROXY=""

# 低速限制阈值（字节/秒，0 表示不限制）
LOW_SPEED_LIMIT=0

# 低速持续时间阈值（秒，超过此时间仍低于限制则中止）
LOW_SPEED_TIME=999999

# POST 缓冲区大小（字节，500MB 用于大文件推送）
POST_BUFFER=524288000

# -----------------------------------------------------------------------------
# 主逻辑
# -----------------------------------------------------------------------------

echo "⚠️  安全警告:"
echo "   本脚本会禁用 Git 的 SSL 证书验证，这会降低安全性！"
echo "   仅建议在以下情况使用:"
echo "   - 内部可信网络环境"
echo "   - 临时解决连接问题后，应尽快恢复 SSL 验证"
echo ""
echo "正在配置 Git SSL 和网络相关设置..."
echo ""

# 禁用 SSL 证书验证（解决 SSL connect error）
if git config --global http.sslVerify "$SSL_VERIFY"; then
    echo "✓ SSL 验证已设置为: $SSL_VERIFY"
else
    echo "✗ SSL 验证设置失败"
fi

# 清除代理设置（解决代理导致的连接问题）
if git config --global --add remote.origin.proxy "$REMOTE_PROXY"; then
    echo "✓ 远程代理已设置为: ${REMOTE_PROXY:-（空，不使用代理）}"
else
    echo "✗ 远程代理设置失败"
fi

# 设置低速限制阈值（0 表示不因低速而中止）
if git config --global http.lowSpeedLimit "$LOW_SPEED_LIMIT"; then
    echo "✓ 低速限制已设置为: $LOW_SPEED_LIMIT 字节/秒"
else
    echo "✗ 低速限制设置失败"
fi

# 设置低速持续时间（允许低速传输的最长时间）
if git config --global http.lowSpeedTime "$LOW_SPEED_TIME"; then
    echo "✓ 低速持续时间已设置为: $LOW_SPEED_TIME 秒"
else
    echo "✗ 低速持续时间设置失败"
fi

# 增大 POST 缓冲区（解决大文件推送失败问题）
if git config --global http.postBuffer "$POST_BUFFER"; then
    echo "✓ POST 缓冲区已设置为: $POST_BUFFER 字节 ($(($POST_BUFFER / 1024 / 1024))MB)"
else
    echo "✗ POST 缓冲区设置失败"
fi

echo ""
echo "配置完成！"
echo ""
echo "如需恢复默认设置，请运行以下命令:"
echo "  git config --global --unset http.sslVerify"
echo "  git config --global --unset remote.origin.proxy"
echo "  git config --global --unset http.lowSpeedLimit"
echo "  git config --global --unset http.lowSpeedTime"
echo "  git config --global --unset http.postBuffer"
