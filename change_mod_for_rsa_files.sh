#!/usr/bin/env bash

# =============================================================================
# 脚本名称: change_mod_for_rsa_files.sh
# 功能描述: 设置 SSH 目录和密钥文件的正确权限，确保 SSH 连接正常工作
# 
# 使用方法:
#   bash change_mod_for_rsa_files.sh
#
# 参数说明:
#   无参数，直接运行即可
#
# 示例:
#   bash change_mod_for_rsa_files.sh
#
# 权限说明:
#   - ~/.ssh/ 目录: 755 (rwxr-xr-x) - 所有者可读写执行，其他用户可读执行
#   - 私钥文件 (id_rsa): 600 (rw-------) - 仅所有者可读写
#   - 公钥文件 (id_rsa.pub): 600 (rw-------) - 仅所有者可读写
#   - known_hosts: 644 (rw-r--r--) - 所有者可读写，其他用户只读
#   - config: 644 (rw-r--r--) - 所有者可读写，其他用户只读
#
# 适用场景:
#   - SSH 连接时提示 "Bad owner or permissions" 错误
#   - 新建或复制 SSH 密钥后需要修正权限
#   - Windows VSCode Remote-SSH 连接失败时
#
# 参考链接:
#   Windows VSCode SSH 错误修复:
#   https://zixizixi.cn/windows_vscode_ssh_error_bad-owner-or-permissions
# =============================================================================

# -----------------------------------------------------------------------------
# 用户自定义配置项（请根据实际情况修改）
# -----------------------------------------------------------------------------

# SSH 目录路径
SSH_DIR="$HOME/.ssh"

# SSH 目录权限（755: 所有者可读写执行，其他用户可读执行）
SSH_DIR_MODE="755"

# 私钥文件权限（600: 仅所有者可读写，这是 SSH 的安全要求）
PRIVATE_KEY_MODE="600"

# 公钥文件权限（600: 仅所有者可读写）
PUBLIC_KEY_MODE="600"

# 配置文件权限（644: 所有者可读写，其他用户只读）
CONFIG_FILE_MODE="644"

# -----------------------------------------------------------------------------
# 主逻辑
# -----------------------------------------------------------------------------

echo "正在设置 SSH 文件权限..."
echo ""

# 记录修改计数
modified_count=0

# 设置 SSH 目录权限
if [[ -d "$SSH_DIR" ]]; then
    if chmod "$SSH_DIR_MODE" "$SSH_DIR"; then
        echo "✓ 目录 $SSH_DIR 权限已设置为 $SSH_DIR_MODE"
        ((modified_count++))
    else
        echo "✗ 目录 $SSH_DIR 权限设置失败"
    fi
else
    echo "⚠ 目录 $SSH_DIR 不存在，跳过"
fi

# 设置私钥文件权限
if [[ -f "$SSH_DIR/id_rsa" ]]; then
    if chmod "$PRIVATE_KEY_MODE" "$SSH_DIR/id_rsa"; then
        echo "✓ 私钥 $SSH_DIR/id_rsa 权限已设置为 $PRIVATE_KEY_MODE"
        ((modified_count++))
    else
        echo "✗ 私钥 $SSH_DIR/id_rsa 权限设置失败"
    fi
else
    echo "⚠ 私钥 $SSH_DIR/id_rsa 不存在，跳过"
fi

# 设置公钥文件权限
if [[ -f "$SSH_DIR/id_rsa.pub" ]]; then
    if chmod "$PUBLIC_KEY_MODE" "$SSH_DIR/id_rsa.pub"; then
        echo "✓ 公钥 $SSH_DIR/id_rsa.pub 权限已设置为 $PUBLIC_KEY_MODE"
        ((modified_count++))
    else
        echo "✗ 公钥 $SSH_DIR/id_rsa.pub 权限设置失败"
    fi
else
    echo "⚠ 公钥 $SSH_DIR/id_rsa.pub 不存在，跳过"
fi

# 设置 known_hosts 文件权限
if [[ -f "$SSH_DIR/known_hosts" ]]; then
    if chmod "$CONFIG_FILE_MODE" "$SSH_DIR/known_hosts"; then
        echo "✓ 文件 $SSH_DIR/known_hosts 权限已设置为 $CONFIG_FILE_MODE"
        ((modified_count++))
    else
        echo "✗ 文件 $SSH_DIR/known_hosts 权限设置失败"
    fi
else
    echo "⚠ 文件 $SSH_DIR/known_hosts 不存在，跳过"
fi

# 设置 config 文件权限
if [[ -f "$SSH_DIR/config" ]]; then
    if chmod "$CONFIG_FILE_MODE" "$SSH_DIR/config"; then
        echo "✓ 文件 $SSH_DIR/config 权限已设置为 $CONFIG_FILE_MODE"
        ((modified_count++))
    else
        echo "✗ 文件 $SSH_DIR/config 权限设置失败"
    fi
else
    echo "⚠ 文件 $SSH_DIR/config 不存在，跳过"
fi

echo ""
echo "完成！共修改了 $modified_count 个文件/目录的权限"
