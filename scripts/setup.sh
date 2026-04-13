#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "=== Claude Manager Setup ==="
echo "Repo: $REPO_DIR"
echo ""

# ─── helper: create symbolic link (requires Windows Developer Mode) ───────────
make_symlink() {
  local link="$1"   # e.g. ~/.claude
  local target="$2" # e.g. repo/.claude

  local win_link win_target
  win_link="$(cygpath -w "$link")"
  win_target="$(cygpath -w "$target")"

  if [ -L "$link" ]; then
    echo "[v] 이미 심볼릭 링크 존재: $link"
    return
  fi

  if [ -d "$link" ]; then
    echo "[!] $link 에 일반 디렉토리가 존재합니다. 먼저 삭제 후 다시 실행하세요."
    echo "    rm -rf \"$link\""
    return 1
  fi

  powershell -Command "New-Item -ItemType SymbolicLink -Path '$win_link' -Target '$win_target'" > /dev/null \
    && echo "[v] 심볼릭 링크 생성: $link -> $target" \
    || { echo "[!] 심볼릭 링크 생성 실패: $link (개발자 모드가 활성화되어 있는지 확인하세요)"; return 1; }
}

# ─── 1. gh CLI 확인 ────────────────────────────────────────────────────────────
echo "--- gh CLI ---"
if ! command -v gh &>/dev/null; then
  echo "[!] gh CLI가 설치되어 있지 않습니다."
  echo "    https://cli.github.com 에서 설치 후 아래를 실행하세요:"
  echo '    echo '"'"'export PATH=$PATH:"/c/Program Files/GitHub CLI"'"'"' >> ~/.bashrc'
else
  echo "[v] $(gh --version | head -1)"
fi

# ─── 2. ~/.claude symlink ──────────────────────────────────────────────────────
echo ""
echo "--- ~/.claude symlink ---"
make_symlink "$HOME/.claude" "$REPO_DIR/.claude"

# ─── 3. ~/.codex symlink ───────────────────────────────────────────────────────
echo ""
echo "--- ~/.codex symlink ---"
if [ -d "$REPO_DIR/codex/.codex" ]; then
  make_symlink "$HOME/.codex" "$REPO_DIR/codex/.codex"
else
  echo "[i] codex/.codex 없음, 스킵"
fi

# ─── 4. MCP 서버 등록 ─────────────────────────────────────────────────────────
echo ""
echo "--- MCP 서버 등록 ---"
bash "$SCRIPT_DIR/add-mcp.sh"

echo ""
echo "=== Setup 완료 ==="
