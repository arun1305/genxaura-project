#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════════════
#  GenXAura — Full Project Setup Script
#  Usage: bash scripts/setup.sh
# ═══════════════════════════════════════════════════════════════════════

set -e

# ── Colors ───────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

STEP=0
step() { STEP=$((STEP+1)); echo -e "\n${CYAN}${BOLD}[Step $STEP]${NC} $1"; }
ok()   { echo -e "${GREEN}✔  $1${NC}"; }
warn() { echo -e "${YELLOW}⚠  $1${NC}"; }
err()  { echo -e "${RED}✖  $1${NC}"; exit 1; }

# ── Banner ────────────────────────────────────────────────────────────────
echo -e "${BOLD}"
echo "  ╔══════════════════════════════════════╗"
echo "  ║        GenXAura Project Setup        ║"
echo "  ╚══════════════════════════════════════╝"
echo -e "${NC}"

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

# ── Prerequisites ─────────────────────────────────────────────────────────
step "Checking prerequisites"

command -v node  >/dev/null 2>&1 || err "Node.js is not installed. Install from https://nodejs.org"
command -v npm   >/dev/null 2>&1 || err "npm is not installed."
command -v git   >/dev/null 2>&1 || err "git is not installed."

NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$NODE_VERSION" -lt 18 ]; then
  err "Node.js 18+ required. Current: $(node -v)"
fi

ok "Node.js $(node -v)"
ok "npm $(npm -v)"
ok "git $(git --version | awk '{print $3}')"

# ── Clone Repositories ────────────────────────────────────────────────────
step "Cloning repositories"

clone_or_pull() {
  local REPO_URL=$1
  local DIR=$2
  local NAME=$3

  if [ -d "$ROOT_DIR/$DIR/.git" ]; then
    warn "$NAME already cloned — pulling latest..."
    git -C "$ROOT_DIR/$DIR" pull --quiet
    ok "$NAME updated"
  else
    echo -e "  Cloning ${BOLD}$NAME${NC}..."
    git clone "$REPO_URL" "$ROOT_DIR/$DIR" --quiet 2>/dev/null || {
      warn "Could not clone $NAME (repo may be private or not exist yet). Skipping."
      return
    }
    ok "$NAME cloned → $DIR/"
  fi
}

clone_or_pull "https://github.com/opengenx/genxaura-backend.git"  "backend"  "Backend"
clone_or_pull "https://github.com/opengenx/genxaura-frontend.git" "frontend" "Frontend"
clone_or_pull "https://github.com/opengenx/genxaura-mobile.git"   "mobile"   "Mobile"

# ── Environment Files ─────────────────────────────────────────────────────
step "Setting up environment files"

copy_env() {
  local DIR=$1
  local EXAMPLE="$ROOT_DIR/$DIR/.env.example"
  local TARGET="$ROOT_DIR/$DIR/.env"

  if [ -f "$TARGET" ]; then
    warn "$DIR/.env already exists — skipping"
  elif [ -f "$EXAMPLE" ]; then
    cp "$EXAMPLE" "$TARGET"
    ok "$DIR/.env created from .env.example"
  else
    warn "$DIR/.env.example not found — skipping"
  fi
}

copy_env "backend"
copy_env "frontend"
copy_env "mobile"

# ── Install Dependencies ──────────────────────────────────────────────────
step "Installing root dependencies (concurrently)"
npm install --silent
ok "Root dependencies installed"

step "Installing backend dependencies"
if [ -f "$ROOT_DIR/backend/package.json" ]; then
  npm install --prefix "$ROOT_DIR/backend" --silent
  ok "Backend dependencies installed"
else
  warn "backend/package.json not found — skipping"
fi

step "Installing frontend dependencies"
if [ -f "$ROOT_DIR/frontend/package.json" ]; then
  npm install --prefix "$ROOT_DIR/frontend" --silent
  ok "Frontend dependencies installed"
else
  warn "frontend/package.json not found — skipping"
fi

step "Installing mobile dependencies"
if [ -f "$ROOT_DIR/mobile/package.json" ]; then
  npm install --prefix "$ROOT_DIR/mobile" --silent
  ok "Mobile dependencies installed"
else
  warn "mobile/package.json not found — skipping"
fi

# ── Summary ───────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}${GREEN}═══════════════════════════════════════════"
echo -e "  ✅  Setup Complete!"
echo -e "═══════════════════════════════════════════${NC}"
echo ""
echo -e "${BOLD}Next steps:${NC}"
echo ""
echo -e "  1. Fill in your credentials in each .env file:"
echo -e "     ${CYAN}backend/.env${NC}   — MongoDB URI, JWT secrets, Firebase keys"
echo -e "     ${CYAN}frontend/.env${NC}  — API URL, Firebase web config"
echo -e "     ${CYAN}mobile/.env${NC}    — API URL, Firebase mobile config"
echo ""
echo -e "  2. Start all services:"
echo -e "     ${CYAN}npm run dev${NC}"
echo ""
echo -e "  3. Or start individually:"
echo -e "     ${CYAN}npm run dev:backend${NC}   → http://localhost:3000"
echo -e "     ${CYAN}npm run dev:frontend${NC}  → http://localhost:3001"
echo -e "     ${CYAN}npm run dev:mobile${NC}    → Expo DevTools"
echo ""
echo -e "  4. Or with Docker:"
echo -e "     ${CYAN}npm run docker:up${NC}"
echo ""
