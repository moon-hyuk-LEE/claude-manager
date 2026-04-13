#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$REPO_DIR/.env"
MCP_CONFIG="$REPO_DIR/mcp-config.json"
CLAUDE_JSON="$HOME/.claude.json"

echo "=== MCP 서버 등록 ==="

# ─── 필수 파일 확인 ────────────────────────────────────────────────────────────
if [ ! -f "$ENV_FILE" ]; then
  cp "$REPO_DIR/.env.example" "$ENV_FILE"
  echo "[!] .env 파일이 없어 .env.example에서 복사했습니다."
  echo "    $ENV_FILE 을 열어 실제 값으로 채운 후 다시 실행하세요."
  exit 1
fi

if [ ! -f "$MCP_CONFIG" ]; then
  echo "[!] mcp-config.json 파일을 찾을 수 없습니다: $MCP_CONFIG"
  exit 1
fi

if [ ! -f "$CLAUDE_JSON" ]; then
  echo "[!] ~/.claude.json 파일을 찾을 수 없습니다."
  exit 1
fi

# ─── jq 확인 ──────────────────────────────────────────────────────────────────
if ! command -v jq &>/dev/null; then
  echo "[!] jq가 설치되어 있지 않습니다."
  echo "    winget install jqlang.jq 또는 https://jqlang.github.io/jq 에서 설치하세요."
  exit 1
fi

# ─── .env 로드 ────────────────────────────────────────────────────────────────
while IFS='=' read -r key value; do
  [[ "$key" =~ ^#|^[[:space:]]*$ ]] && continue
  [ -z "$key" ] || [ -z "$value" ] && continue
  export "$key=$value"
done < "$ENV_FILE"

# ─── Claude Code 프로세스 감지 및 종료 ────────────────────────────────────────
CLAUDE_PROCS=$(tasklist 2>/dev/null | grep -i "Claude.exe" || true)
if [ -n "$CLAUDE_PROCS" ]; then
  echo "[!] 실행 중인 Claude Code 프로세스가 감지되었습니다:"
  echo "$CLAUDE_PROCS"
  echo ""
  read -r -p "MCP 적용을 위해 Claude Code를 종료하시겠습니까? [y/N] " confirm
  if [[ "$confirm" =~ ^[Yy]$ ]]; then
    taskkill /F /IM "Claude.exe" 2>/dev/null && echo "[v] Claude Code 종료 완료" || echo "[!] 종료 실패"
  else
    echo "[i] Claude Code를 종료하지 않았습니다. 등록 후 수동으로 재시작하세요."
  fi
  echo ""
fi

# ─── ${VAR} 치환 후 ~/.claude.json에 병합 ─────────────────────────────────────
SUBSTITUTED=$(envsubst < "$MCP_CONFIG")

# 기존 mcpServers와 병합 (mcp-config.json의 값이 우선)
MERGED=$(jq \
  --argjson new "$(echo "$SUBSTITUTED" | jq '.mcpServers')" \
  '.mcpServers = (.mcpServers // {} | . + $new)' \
  "$CLAUDE_JSON")

echo "$MERGED" > "$CLAUDE_JSON"
echo "[v] mcpServers 등록 완료"
echo ""
echo "Claude Code를 시작하면 MCP 서버가 활성화됩니다."
