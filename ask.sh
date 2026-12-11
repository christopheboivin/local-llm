#!/usr/bin/env bash
# Smoke test: ./ask.sh "Your question"   (needs uv: winget install astral-sh.uv)
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
export PORT
exec uv run --quiet ask.py "$@"
