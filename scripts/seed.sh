#!/usr/bin/env bash
# ═══════════════════════════════════════════════════════════════
#  GenXAura — Seed Script
#  Seeds the admin user and sample data into MongoDB.
#  Usage: bash scripts/seed.sh
# ═══════════════════════════════════════════════════════════════

set -e

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"

echo ""
echo "🌱  Running GenXAura seeders..."
echo ""

if [ ! -f "$BACKEND_DIR/package.json" ]; then
  echo "❌  backend/package.json not found. Clone the backend repo first."
  exit 1
fi

cd "$BACKEND_DIR"

# Seed admin user
if [ -f "src/scripts/seed-admin.ts" ]; then
  echo "→  Seeding admin user..."
  npx ts-node -r tsconfig-paths/register src/scripts/seed-admin.ts
else
  echo "⚠  seed-admin.ts not found in backend/src/scripts/"
fi

echo ""
echo "✅  Seeding complete."
echo ""
