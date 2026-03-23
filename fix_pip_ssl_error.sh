#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: fix_pip_ssl_error.sh
# 功能描述: 修复 pip SSL 证书验证错误
# =============================================================================
#
# 使用方法 (Usage):
#   ./fix_pip_ssl_error.sh
#
# 功能说明:
#   当使用 pip 安装包时遇到 SSL 证书验证错误（如 SSLError、CERTIFICATE_VERIFY_FAILED），
#   可运行此脚本快速修复。脚本会切换到国内镜像源并添加信任主机配置。
#
# 常见错误信息:
#   - SSLError: [SSL: CERTIFICATE_VERIFY_FAILED]
#   - SSL: CERTIFICATE_VERIFY_FAILED certificate verify failed
#   - Could not fetch URL https://pypi.org/simple/xxx/
#
# 其他解决方案:
#   - Windows: 检查"网络和 Internet 设置"，关闭"手动设置代理"开关
#   - macOS: 运行 /Applications/Python X.X/Install Certificates.command
#   - Linux: 更新 ca-certificates 包
#
# =============================================================================

# =============================================================================
# 用户自定义配置项（可根据需要修改）
# =============================================================================

# 修复 SSL 错误使用的镜像源（使用 HTTP 协议绕过 SSL 验证）
MIRROR_URL="http://pypi.tuna.tsinghua.edu.cn/simple/"

# 镜像源主机名（用于 trusted-host 配置）
MIRROR_HOST="pypi.tuna.tsinghua.edu.cn"

# =============================================================================
# 脚本逻辑（一般无需修改）
# =============================================================================

# 检查 pip 命令是否存在
if ! command -v pip &> /dev/null; then
    echo "[错误] 未找到 pip 命令，请先安装 Python 和 pip"
    exit 1
fi

echo "正在修复 pip SSL 证书验证错误..."

# 设置镜像源和信任主机
pip config set global.index-url "$MIRROR_URL"
pip config set global.trusted-host "$MIRROR_HOST"

if [ $? -eq 0 ]; then
    echo ""
    echo "[成功] pip SSL 错误修复完成！"
    echo "已应用以下配置:"
    echo "  - index-url: ${MIRROR_URL}"
    echo "  - trusted-host: ${MIRROR_HOST}"
    echo ""
    echo "提示:"
    echo '  - 如果问题仍未解决，Windows 用户请检查"网络和 Internet 设置"中的代理设置'
    echo "  - 可运行 'pip config list' 查看当前配置"
else
    echo "[错误] 配置修改失败，请检查 pip 是否正确安装"
    exit 1
fi
