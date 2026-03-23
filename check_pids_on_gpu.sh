#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: check_pids_on_gpu.sh
# 功能描述: 查看正在使用 GPU 设备的进程信息
# =============================================================================
#
# 使用方法 (Usage):
#   ./check_pids_on_gpu.sh
#
# 功能说明:
#   使用 fuser 命令检查哪些进程正在访问 NVIDIA GPU 设备文件
#   显示进程 ID、用户、命令等详细信息
#
# 输出示例:
#                      USER        PID ACCESS COMMAND
#   /dev/nvidia0:      root      12345 F...m  python
#   /dev/nvidia1:      user      67890 F...m  pytorch
#
# 示例:
#   ./check_pids_on_gpu.sh
#   sudo ./check_pids_on_gpu.sh    # 以 root 权限运行可查看更多进程信息
#
# 依赖:
#   - fuser (通常预装在 Linux 系统中，属于 psmisc 包)
#   - NVIDIA GPU 驱动 (需要 /dev/nvidia* 设备文件)
#
# =============================================================================

# =============================================================================
# 用户自定义配置项
# =============================================================================

# GPU 设备文件路径模式
GPU_DEVICE_PATTERN="/dev/nvidia*"

# =============================================================================
# 主逻辑
# =============================================================================

# 检查 fuser 命令是否可用
if ! command -v fuser &> /dev/null; then
    echo "错误: fuser 命令不可用"
    echo "请安装 psmisc 包: sudo apt install psmisc (Debian/Ubuntu)"
    echo "                  sudo yum install psmisc (CentOS/RHEL)"
    exit 1
fi

# 检查 GPU 设备是否存在
gpu_devices=$(ls $GPU_DEVICE_PATTERN 2>/dev/null)
if [ -z "$gpu_devices" ]; then
    echo "错误: 未找到 GPU 设备 ($GPU_DEVICE_PATTERN)"
    echo "可能的原因:"
    echo "  1. 系统中没有 NVIDIA GPU"
    echo "  2. NVIDIA 驱动未安装或未加载"
    echo "  3. 没有权限访问设备文件"
    exit 1
fi

# 显示 GPU 设备上的进程信息
echo "正在检查 GPU 设备上的进程..."
echo ""
fuser -v $GPU_DEVICE_PATTERN 2>&1
