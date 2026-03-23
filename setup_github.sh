#!/usr/bin/env bash

# =============================================================================
# 脚本名称: setup_github.sh
# 功能描述: 配置 Git 全局用户信息和凭证存储方式
# 
# 使用方法:
#   bash setup_github.sh
#
# 参数说明:
#   无参数，直接运行即可
#
# 示例:
#   bash setup_github.sh
#
# 注意事项:
#   - credential.helper store 会将凭证以明文形式存储在 ~/.git-credentials 文件中
#   - 如需更安全的凭证存储方式，可考虑使用 credential.helper cache 或系统钥匙串
# =============================================================================

# -----------------------------------------------------------------------------
# 用户自定义配置项（请根据实际情况修改）
# -----------------------------------------------------------------------------

# Git 用户名（显示在 commit 记录中）
GIT_USER_NAME="Dian Chen"

# Git 邮箱地址（显示在 commit 记录中）
GIT_USER_EMAIL="okcd00@qq.com"

# 凭证存储方式: store（明文存储）、cache（内存缓存）、osxkeychain（macOS钥匙串）
GIT_CREDENTIAL_HELPER="store"

# -----------------------------------------------------------------------------
# 主逻辑
# -----------------------------------------------------------------------------

echo "正在配置 Git 全局设置..."

# 配置用户名
if git config --global user.name "$GIT_USER_NAME"; then
    echo "✓ 用户名已设置为: $GIT_USER_NAME"
else
    echo "✗ 用户名设置失败"
fi

# 配置邮箱
if git config --global user.email "$GIT_USER_EMAIL"; then
    echo "✓ 邮箱已设置为: $GIT_USER_EMAIL"
else
    echo "✗ 邮箱设置失败"
fi

# 配置凭证存储方式
if git config --global credential.helper "$GIT_CREDENTIAL_HELPER"; then
    echo "✓ 凭证存储方式已设置为: $GIT_CREDENTIAL_HELPER"
else
    echo "✗ 凭证存储方式设置失败"
fi

# 安全提示
echo ""
echo "⚠️  安全提示:"
echo "   credential.helper store 会将 Git 凭证以明文形式存储在 ~/.git-credentials 文件中"
echo "   如果对安全性有更高要求，建议使用以下替代方案:"
echo "   - macOS: git config --global credential.helper osxkeychain"
echo "   - Linux: git config --global credential.helper cache"
echo ""
echo "配置完成！"
