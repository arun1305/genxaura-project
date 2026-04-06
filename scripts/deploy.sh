#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════
#  GenXAura — Deployment Script
#  Pulls latest code for all repos and restarts services.
#  Usage: bash scripts/deploy.sh [backend|frontend|mobile|all]
# ═══════════════════════════════════════════════════════════════

set -e

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="${1:-all}"

RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'; BOLD='\033[1m'
ok()   { echo -e "${GREEN}✔  $1${NC}"; }
info() { echo -e "${CYAN}→  $1${NC}"; }
err()  { echo -e "${RED}✖  $1${NC}"; exit 1; }

deploy_service() {
  local DIR="$ROOT_DIR/$1"
  local NAME="$2"

  if [ ! -d "$DIR/.git" ]; then
    err "$NAME directory not found or not a git repo: $DIR"
  fi

  info "Deploying $NAME..."
  git -C "$DIR" pull --quiet
  npm install --prefix "$DIR" --silent
  [ "$1" != "mobile" ] && npm run build --prefix "$DIR" --silent || true
  ok "$NAME deployed"
}

echo -e "\n${BOLD}GenXAura Deployment${NC}\n"

case "$TARGET" in
  backend)  deploy_service "backend"  "Backend"  ;;
  frontend) deploy_service "frontend" "Frontend" ;;
  mobile)   deploy_service "mobile"   "Mobile"   ;;
  all)
    deploy_service "backend"  "Backend"
    deploy_service "frontend" "Frontend"
    deploy_service "mobile"   "Mobile"
    ;;
  *) err "Unknown target: $TARGET. Use: backend | frontend | mobile | all" ;;
esac

echo -e "\n${GREEN}${BOLD}✅  Deployment complete!${NC}\n"
