#!/usr/bin/env bash
# One command to make a fresh clone of OpsBrain usable from Kiro (and Claude Code, Codex, Gemini).
#
#     bash scripts/setup.sh            # everything below
#     bash scripts/setup.sh --no-mcp   # skip writing MCP configs
#     bash scripts/setup.sh --codex    # also register ms-ops in ~/.codex/config.toml (global)
#
# What it does:
#   1. Python venv     -- .venv with the MCP server dependencies (requirements-mcp.txt)
#   2. sync-skills.sh  -- copies .claude/skills into .kiro/skills and the other agent folders.
#                         Repo-local only: nothing is linked into ~/.claude/skills.
#   3. sync-mcp.sh     -- points the ms-ops MCP server at this clone's .venv python.
#                         Writes project files only, unless --codex is given.
#
# Safe to re-run. Does not touch any global config unless you pass --codex.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

MCP=1; CODEX=0
for a in "$@"; do
  case "$a" in
    --no-mcp) MCP=0 ;;
    --codex) CODEX=1 ;;
    -h|--help) sed -n 2,15p "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

echo "[1/3] Python venv and MCP dependencies"
[[ -x .venv/bin/python ]] || python3 -m venv .venv
.venv/bin/pip install -q -r requirements-mcp.txt
echo "  .venv ready"

echo "[2/3] skills for Kiro / Codex / Gemini / OpenCode (repo-local)"
MSOPS_NO_GLOBAL_SKILLS=1 bash scripts/sync-skills.sh | tail -3

if [[ $MCP -eq 1 ]]; then
  echo "[3/3] MCP config"
  OPSBRAIN_CODEX=$CODEX bash scripts/sync-mcp.sh | grep -E "OK|SKIP|WARN" || true
else
  echo "[3/3] MCP config: skipped"
fi

echo
echo "Done. Start Kiro CLI from this folder:  kiro-cli chat"
echo "Then try: Review acme-retail and tell me which WAFR findings are still open."
