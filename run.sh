#!/bin/bash
# 2048游戏启动脚本

# 错误处理
set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查依赖
check_dependency() {
    if ! command -v "$1" &> /dev/null; then
        echo -e "${RED}错误: 找不到 $1${NC}"
        echo "请安装必要的依赖："
        echo "  OCaml: https://ocaml.org/install"
        echo "  Dune: https://dune.build"
        exit 1
    fi
}

# 显示信息
echo -e "${GREEN}2048 游戏启动器${NC}"

# 检查必要的程序
echo -e "${YELLOW}检查依赖...${NC}"
check_dependency "ocamlc"
check_dependency "dune"

# 构建项目
echo -e "${YELLOW}构建项目...${NC}"
dune build || {
    echo -e "${RED}构建失败！${NC}"
    exit 1
}

# 运行游戏
echo -e "${GREEN}启动游戏...${NC}"
dune exec game2048 || {
    echo -e "${RED}游戏异常退出！${NC}"
    # 确保终端恢复正常
    tput reset
    exit 1
}