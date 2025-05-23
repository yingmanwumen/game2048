# 2048 Game in OCaml

> 注：本项目完全由 AI 辅助开发。

一个用OCaml实现的命令行版本2048游戏。

## 功能特点

- 完整的2048游戏逻辑
- 彩色终端界面
- 即时按键响应（无需回车）
- 分数统计
- 游戏结束检测
- 胜利检测（达到2048）

## 环境要求

- OCaml (>= 4.08)
- Dune (>= 3.0)
- Unix/类Unix系统（需要支持终端控制）

## 安装与编译

1. 确保已安装OCaml和Dune：
   ```bash
   # 在macOS上使用Homebrew
   brew install ocaml opam
   opam init
   opam install dune

   # 在Ubuntu/Debian上
   sudo apt update
   sudo apt install ocaml dune
   
   # 在CentOS/RHEL/Fedora上
   sudo yum install ocaml dune
   # 或使用dnf (Fedora)
   sudo dnf install ocaml dune
   
   # 在Arch Linux上
   sudo pacman -S ocaml dune
   ```

2. 编译项目：
   ```bash
   dune build
   ```

3. 运行游戏：
   ```bash
   dune exec game2048
   ```

   或使用提供的脚本：
   ```bash
   ./run.sh
   ```

## 游戏控制

- `w` - 向上移动
- `s` - 向下移动
- `a` - 向左移动
- `d` - 向右移动
- `r` - 重新开始游戏
- `q` - 退出游戏

注意：游戏使用即时按键模式，按下按键后会立即响应，无需按回车键。

## 游戏规则

1. 使用WASD键移动数字
2. 相同数字的瓷砖在碰撞时会合并成它们的和
3. 每次有效移动后会在空位置随机出现一个新数字（2或4）
4. 目标是创造出数字2048
5. 当无法再移动或合并时游戏结束

## 项目结构

- `game.ml` - 游戏核心逻辑（移动、合并、胜负判定）
- `ui.ml` - 用户界面和显示（终端绘制、颜色处理）
- `main.ml` - 主程序（游戏循环、输入处理）
- `dune` - Dune构建配置
- `dune-project` - 项目配置
- `run.sh` - 便捷启动脚本

## 特别说明

1. 终端兼容性：
   - 游戏需要一个支持ANSI转义序列的终端
   - 在某些终端模拟器中可能需要适当的配置

2. 故障排除：
   - 如果游戏显示异常，请确保终端支持ANSI颜色
   - 如果按键没有即时响应，请确保终端没有特殊的输入模式设置

3. 退出游戏：
   - 使用'q'键正常退出
   - 终端设置会自动恢复
   - 如果终端显示异常，可以尝试运行`reset`命令

享受游戏吧！
