#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$REPO_DIR/.env"

echo "=== 환경변수 등록 ==="

# ─── Claude Code 프로세스 감지 및 종료 ────────────────────────────────────────
CLAUDE_PROCS=$(tasklist 2>/dev/null | grep -i "Claude.exe" || true)
if [ -n "$CLAUDE_PROCS" ]; then
  echo "[!] 실행 중인 Claude Code 프로세스가 감지되었습니다:"
  echo "$CLAUDE_PROCS"
  echo ""
  read -r -p "환경변수 적용을 위해 Claude Code를 종료하시겠습니까? [y/N] " confirm
  if [[ "$confirm" =~ ^[Yy]$ ]]; then
    taskkill /F /IM "Claude.exe" 2>/dev/null && echo "[v] Claude Code 종료 완료" || echo "[!] 종료 실패"
  else
    echo "[i] Claude Code를 종료하지 않았습니다. 환경변수 적용을 위해 수동으로 재시작하세요."
  fi
  echo ""
fi

if [ ! -f "$ENV_FILE" ]; then
  cp "$REPO_DIR/.env.example" "$ENV_FILE"
  echo "[!] .env 파일이 없어 .env.example에서 복사했습니다."
  echo "    $ENV_FILE 을 열어 실제 값으로 채운 후 다시 실행하세요."
  exit 1
fi

count=0
while IFS='=' read -r key value; do
  [[ "$key" =~ ^#|^[[:space:]]*$ ]] && continue
  [ -z "$value" ] && continue
  powershell -Command "[System.Environment]::SetEnvironmentVariable('$key', '$value', 'User')" 2>/dev/null \
    && echo "[v] $key 등록 완료" \
    && ((count++)) \
    || echo "[!] $key 등록 실패"
done < "$ENV_FILE"

echo "[v] 총 ${count}개 환경변수 등록 완료 (새 터미널을 열어야 적용됩니다)"
