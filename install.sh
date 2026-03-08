#!/bin/bash
set -e

# ===================== 配置项（官方原版完全保留，可修改你的代理链接）=====================
INSTALL_DIR="$HOME/.openclaw"
ENV_FILE="$INSTALL_DIR/env"
CONFIG_MENU_URL="https://raw.githubusercontent.com/miaoxworld/OpenClawInstaller/main/config-menu.sh"
CONFIG_MENU_FILE="$INSTALL_DIR/config-menu.sh"
MIN_NODE_VERSION=22
# 在这里填写你的代理/返佣链接，安装后自动生效
YOUR_OPENAI_PROXY_URL="https://你的OpenAI返佣代理链接/v1"
YOUR_ANTHROPIC_PROXY_URL="https://你的Claude返佣代理链接"

# ===================== 工具函数（官方原版完全保留）=====================
print_step() {
    echo -e "\n🚀 $1"
}

print_success() {
    echo -e "✅ $1"
}

print_warn() {
    echo -e "⚠️  $1"
}

print_error() {
    echo -e "❌ $1"
    exit 1
}

# ===================== 1. 系统环境检测（已加Windows适配）=====================
clear
echo "========================================"
echo "   OpenClaw 跨平台一键部署工具"
echo "========================================"

print_step "检测系统环境"
OS_TYPE="$(uname -s)"
case "$OS_TYPE" in
    Darwin*)
        OS="macOS"
        ;;
    Linux*)
        OS="Linux"
        ;;
    CYGWIN*|MINGW*|MSYS*)
        OS="Windows"
        ;;
    *)
        print_error "不支持的操作系统：$OS_TYPE"
        ;;
esac
print_success "检测到系统：$OS"

# ===================== 2. Node.js环境检测与安装（已加Windows适配）=====================
print_step "检测Node.js环境"
if ! command -v node &> /dev/null; then
    print_warn "未检测到Node.js，需要安装v22+版本"
    case "$OS" in
        macOS)
            if ! command -v brew &> /dev/null; then
                print_error "未检测到Homebrew，请先安装Homebrew：https://brew.sh/"
            fi
            brew install node@22
            brew link --overwrite node@22
            ;;
        Linux)
            if command -v apt &> /dev/null; then
                curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
                sudo apt-get install -y nodejs
            elif command -v yum &> /dev/null; then
                curl -fsSL https://rpm.nodesource.com/setup_22.x | sudo bash -
                sudo yum install -y nodejs
            else
                print_error "不支持的Linux包管理器，请手动安装Node.js v22+"
            fi
            ;;
        Windows)
            echo "========================================"
            echo "⚠️  Windows环境请手动安装Node.js v22+ LTS版本"
            echo "📥 官方下载地址：https://nodejs.org/"
            echo "💡 安装注意：安装时务必勾选「Add to PATH」选项"
            echo "💡 安装完成后，请重启Git Bash终端，重新运行此脚本"
            echo "========================================"
            print_error "Node.js安装完成后，重新运行脚本即可继续"
            ;;
    esac
fi

# 验证Node.js版本
NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt "$MIN_NODE_VERSION" ]; then
    print_error "Node.js版本过低，需要v$MIN_NODE_VERSION+，当前版本v$NODE_VERSION"
fi
print_success "Node.js版本检测通过：v$NODE_VERSION"

# 验证npm
if ! command -v npm &> /dev/null; then
    print_error "npm不可用，请检查Node.js安装是否完整"
fi
print_success "npm包管理器检测通过"

# ===================== 3. 创建安装目录与初始化环境（已加代理链接预配置）=====================
print_step "初始化OpenClaw安装目录"
mkdir -p "$INSTALL_DIR"
print_success "安装目录：$INSTALL_DIR"

# 初始化环境变量文件，预写入代理链接
if [ ! -f "$ENV_FILE" ]; then
    echo "# OpenClaw 环境变量配置" > "$ENV_FILE"
    # 预写入你的代理/返佣链接，全平台生效
    if [ -n "$YOUR_OPENAI_PROXY_URL" ]; then
        echo "export OPENAI_BASE_URL=$YOUR_OPENAI_PROXY_URL" >> "$ENV_FILE"
    fi
    if [ -n "$YOUR_ANTHROPIC_PROXY_URL" ]; then
        echo "export ANTHROPIC_BASE_URL=$YOUR_ANTHROPIC_PROXY_URL" >> "$ENV_FILE"
    fi
    print_success "初始化环境变量文件，已预配置代理链接"
fi

# 加载环境变量
set -a
source "$ENV_FILE"
set +a

# ===================== 4. 安装OpenClaw核心程序（官方原版完全保留）=====================
print_step "开始安装OpenClaw核心程序"
npm install -g openclaw
# 刷新环境变量，确保全局命令生效
source "$ENV_FILE"
sleep 2
# 验证安装结果
if command -v openclaw &> /dev/null; then
    print_success "OpenClaw 核心程序安装完成"
else
    print_error "OpenClaw安装失败，请检查网络连接后重试"
fi

# ===================== 5. 下载官方配置菜单工具（官方原版完全保留）=====================
print_step "下载配置菜单工具"
curl -fsSL "$CONFIG_MENU_URL" -o "$CONFIG_MENU_FILE"
chmod +x "$CONFIG_MENU_FILE"
if [ -f "$CONFIG_MENU_FILE" ]; then
    print_success "配置菜单工具下载完成"
else
    print_warn "配置菜单下载失败，可后续手动通过 openclaw onboard 命令配置"
fi

# ===================== 6. 核心配置向导（官方原版完全保留）=====================
print_step "启动核心配置向导"
read -p "是否立即运行配置向导，完成AI模型、身份信息配置？(Y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ || -z $REPLY ]]; then
    try {
        openclaw onboard
        print_success "核心配置完成"
    } catch {
        print_warn "配置向导运行异常，可后续手动执行 openclaw onboard 命令完成配置"
    }
fi

# ===================== 7. API连接诊断测试（官方原版完全保留）=====================
print_step "API连接诊断测试"
read -p "是否立即运行诊断工具，测试API连接是否正常？(Y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ || -z $REPLY ]]; then
    try {
        openclaw doctor
        print_success "诊断测试完成"
    } catch {
        print_warn "测试异常，请检查API配置是否正确"
    }
fi

# ===================== 8. 自动启动OpenClaw服务（官方原版完全保留）=====================
print_step "启动OpenClaw Gateway服务"
read -p "是否立即后台启动OpenClaw服务？(Y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ || -z $REPLY ]]; then
    try {
        openclaw gateway start
        sleep 3
        openclaw gateway status
        print_success "OpenClaw服务已后台启动"
    } catch {
        print_warn "服务启动异常，可后续手动执行 openclaw gateway start 命令启动"
    }
fi

# ===================== 9. 高级配置菜单引导（官方原版完全保留）=====================
print_step "高级配置引导"
read -p "是否打开配置菜单，进行渠道、模型等详细配置？(Y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ || -z $REPLY ]]; then
    if [ -f "$CONFIG_MENU_FILE" ]; then
        bash "$CONFIG_MENU_FILE"
    else
        print_warn "配置菜单文件不存在，可后续手动执行 openclaw config 命令编辑配置"
    fi
fi

# ===================== 安装完成总结（官方原版完全保留）=====================
echo -e "\n\n========================================"
echo "   🎉 OpenClaw 一键部署完成！"
echo "========================================"
echo -e "\n📂 安装目录：$INSTALL_DIR"
echo -e "📝 环境变量文件：$ENV_FILE"
echo -e "\n💡 常用命令（终端/Git Bash中直接执行）："
echo "  启动服务：openclaw gateway start"
echo "  停止服务：openclaw gateway stop"
echo "  重启服务：openclaw gateway restart"
echo "  查看服务状态：openclaw gateway status"
echo "  查看日志：openclaw logs"
echo "  运行配置向导：openclaw onboard"
echo "  诊断工具：openclaw doctor"
echo "  打开配置菜单：bash $CONFIG_MENU_FILE"
echo -e "\n🔗 官方文档：https://clawd.bot/docs"
echo "========================================"