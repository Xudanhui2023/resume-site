#!/usr/bin/env bash
#
# 简历网站部署脚本
# 用法:
#   ./deploy.sh           # 部署到 Vercel（需要先安装 Vercel CLI）
#   ./deploy.sh preview   # 本地预览
#   ./deploy.sh build     # 仅确认文件完整性
#

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_NAME="resume-xudanhui"

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

log()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn() { echo -e "${RED}[WARN]${NC}  $*"; }
info() { echo -e "${CYAN}[*]${NC}    $*"; }

# ── 检查必需文件 ──
check_files() {
    log "检查项目文件..."
    local missing=0
    for f in index.html avatar.jpg vercel.json; do
        if [ -f "$PROJECT_DIR/$f" ]; then
            local size
            size=$(wc -c < "$PROJECT_DIR/$f" 2>/dev/null | tr -d ' ')
            info "  ✓ $f  (${size} bytes)"
        else
            warn "  ✗ $f  缺失"
            missing=1
        fi
    done
    return $missing
}

# ── 本地预览 ──
do_preview() {
    check_files || return 1
    log "启动本地预览服务器..."
    info "打开浏览器访问: http://localhost:3000"

    if command -v python3 &>/dev/null; then
        cd "$PROJECT_DIR" && python3 -m http.server 3000
    elif command -v python &>/dev/null; then
        cd "$PROJECT_DIR" && python -m http.server 3000
    elif command -v npx &>/dev/null; then
        npx serve "$PROJECT_DIR" -l 3000
    else
        warn "未找到 Python 或 Node.js，请手动打开 index.html"
        return 1
    fi
}

# ── 部署到 Vercel ──
do_deploy() {
    check_files || return 1

    if ! command -v vercel &>/dev/null; then
        warn "未安装 Vercel CLI"
        info "安装命令: npm i -g vercel"
        info "或通过 npx 运行: npx vercel"
        read -rp "是否使用 npx vercel 部署? [y/N] " confirm
        if [[ "$confirm" =~ ^[Yy]$ ]]; then
            cd "$PROJECT_DIR" && npx vercel --prod
        else
            return 1
        fi
    else
        log "部署到 Vercel ..."
        cd "$PROJECT_DIR" && vercel --prod
    fi

    log "部署完成!"
}

# ── 入口 ──
case "${1:-deploy}" in
    preview)
        do_preview
        ;;
    build|check)
        check_files
        log "文件检查完毕"
        ;;
    deploy)
        do_deploy
        ;;
    *)
        echo "用法: $0 {deploy|preview|build}"
        ;;
esac
