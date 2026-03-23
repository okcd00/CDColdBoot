#!/usr/bin/env bash
#
# =============================================================================
# 脚本名称: set_cuda.sh
# 功能描述: 设置 CUDA 环境变量，切换不同版本的 CUDA
# =============================================================================
#
# 使用方法 (Usage):
#   source set_cuda.sh [版本号]
#
# 参数说明:
#   版本号    可选，CUDA 版本号（如 10.2, 11.8），不指定则使用默认版本
#
# 示例:
#   source set_cuda.sh          # 使用默认 CUDA 版本
#   source set_cuda.sh 11.8     # 切换到 CUDA 11.8
#   source set_cuda.sh 12.1     # 切换到 CUDA 12.1
#
# 注意事项:
#   1. 此脚本必须使用 source 命令执行，否则环境变量不会在当前 shell 生效
#   2. 正确: source set_cuda.sh 或 . set_cuda.sh
#   3. 错误: bash set_cuda.sh 或 ./set_cuda.sh (这样执行后环境变量不会保留)
#
# =============================================================================

# =============================================================================
# 用户自定义配置项
# =============================================================================

# 默认 CUDA 版本号（不含 "cuda-" 前缀）
DEFAULT_CUDA_VERSION="10.2"

# CUDA 安装基础路径
CUDA_BASE_PATH="/usr/local"

# =============================================================================
# 主逻辑
# =============================================================================

# 获取 CUDA 版本：优先使用参数，否则使用默认值
cuda_version="${1:-$DEFAULT_CUDA_VERSION}"

# 构建完整的 CUDA 目录路径
cuda_dir="${CUDA_BASE_PATH}/cuda-${cuda_version}"

# 列出可用的 CUDA 版本
list_available_versions() {
    echo "可用的 CUDA 版本:"
    for dir in "${CUDA_BASE_PATH}"/cuda-*; do
        if [ -d "$dir" ]; then
            version=$(basename "$dir" | sed 's/cuda-//')
            echo "  - ${version}"
        fi
    done
}

# 检查指定的 CUDA 版本目录是否存在
if [ ! -d "$cuda_dir" ]; then
    echo "错误: CUDA 版本 ${cuda_version} 不存在 (路径: ${cuda_dir})"
    echo ""
    list_available_versions
    return 1 2>/dev/null || exit 1
fi

# 设置环境变量
export PATH="${cuda_dir}/bin:$PATH"
export LD_LIBRARY_PATH="${cuda_dir}/lib64:${cuda_dir}/extras/CUPTI/lib64:/usr/local/nccl/lib:/usr/lib:/usr/local/lib:$LD_LIBRARY_PATH"
export CUDA_HOME="${cuda_dir}/"

echo "已切换到 CUDA ${cuda_version}"
echo "  CUDA_HOME: ${CUDA_HOME}"
echo "  PATH 已更新"
echo "  LD_LIBRARY_PATH 已更新"
