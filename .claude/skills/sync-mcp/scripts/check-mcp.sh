#!/usr/bin/env bash
# ~/.claude.json의 mcpServers와 mcp-config.json을 비교해 누락 항목을 출력한다.
# 사용법: check-mcp.sh [REPO_ROOT]
set -e

REPO_ROOT="${1:-$(pwd)}"
CLAUDE_JSON="$HOME/.claude.json"
MCP_CONFIG="$REPO_ROOT/mcp-config.json"
ENV_EXAMPLE="$REPO_ROOT/.env.example"

# ─── 필수 파일 확인 ────────────────────────────────────────────────────────────
if ! command -v jq &>/dev/null; then
  echo "ERROR: jq가 설치되어 있지 않습니다."
  exit 1
fi

if [ ! -f "$CLAUDE_JSON" ]; then
  echo "ERROR: ~/.claude.json 파일을 찾을 수 없습니다."
  exit 1
fi

if [ ! -f "$MCP_CONFIG" ]; then
  echo "ERROR: mcp-config.json 파일을 찾을 수 없습니다: $MCP_CONFIG"
  exit 1
fi

# ─── mcpServers 키 목록 추출 ───────────────────────────────────────────────────
CLAUDE_KEYS=$(jq -r '.mcpServers // {} | keys[]' "$CLAUDE_JSON" | sort)
CONFIG_KEYS=$(jq -r '.mcpServers // {} | keys[]' "$MCP_CONFIG" | sort)

# ─── 누락 항목 (claude.json에는 있으나 mcp-config.json에 없는 것) ───────────────
MISSING=$(comm -23 <(echo "$CLAUDE_KEYS") <(echo "$CONFIG_KEYS"))

# ─── 잉여 항목 (mcp-config.json에는 있으나 claude.json에 없는 것) ──────────────
STALE=$(comm -13 <(echo "$CLAUDE_KEYS") <(echo "$CONFIG_KEYS"))

echo "=== MCP Sync Check ==="
echo ""

if [ -z "$MISSING" ]; then
  echo "[v] 누락된 MCP 없음"
else
  echo "[!] mcp-config.json에 추가 필요한 MCP:"
  while IFS= read -r key; do
    echo "  - $key"
    # 해당 MCP의 env 키 목록 출력
    ENV_KEYS=$(jq -r --arg k "$key" '.mcpServers[$k].env // {} | keys[]' "$CLAUDE_JSON")
    if [ -n "$ENV_KEYS" ]; then
      echo "    env 변수:"
      while IFS= read -r env_key; do
        # .env.example에 이미 있는지 확인
        if grep -q "^${env_key}=" "$ENV_EXAMPLE" 2>/dev/null; then
          echo "      $env_key [.env.example 존재]"
        else
          echo "      $env_key [.env.example 누락]"
        fi
      done <<< "$ENV_KEYS"
    fi
  done <<< "$MISSING"
fi

echo ""

if [ -z "$STALE" ]; then
  echo "[v] 잉여 항목 없음"
else
  echo "[i] mcp-config.json에만 있는 항목 (claude.json에서 제거됐을 수 있음):"
  while IFS= read -r key; do
    echo "  - $key"
  done <<< "$STALE"
fi

echo ""
echo "claude.json 총 MCP: $(echo "$CLAUDE_KEYS" | grep -c . || echo 0)개"
echo "mcp-config.json 총 MCP: $(echo "$CONFIG_KEYS" | grep -c . || echo 0)개"
