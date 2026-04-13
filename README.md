# Claude Manager

개인 Claude Code 전역 설정 관리 repo입니다.

## 구조

```
claude-manager/
  .claude/
    settings.json        # 전역 설정 (hooks, plugins, statusLine 등)
    settings.local.json  # 머신별 오버라이드 (gitignore)
  .codex/
    config.tmol        
    config.local.toml
  .mcp.json              # 실제 MCP 설정 - API 키 포함 (gitignore)
  .mcp.json.example      # MCP 설정 템플릿
  .gitignore             # whitelist 방식
```

---

## 새 머신 셋업

### 1. 사전 준비 - gh CLI 설치

설치 여부 확인:
```bash
gh --version
```

없으면 https://cli.github.com 에서 설치 후 Git Bash PATH 등록:
```bash
echo 'export PATH=$PATH:"/c/Program Files/GitHub CLI"' >> ~/.bashrc
source ~/.bashrc
```

gh 로그인:
```bash
gh auth login
```

### 2. repo clone

```bash
gh repo clone <your-username>/claude-manager
cd claude-manager
```

### 3. 개발자 모드 활성화 (심볼릭 링크 필수 조건)

`scripts/setup.sh`가 심볼릭 링크를 생성하기 위해 **Windows 개발자 모드**가 필요합니다.

설정 → 개인정보 및 보안 → 개발자용 → **개발자 모드 ON**

> 개발자 모드 없이 실행하면 심볼릭 링크 생성이 실패합니다. 관리자 PowerShell에서 실행하는 것으로 대체 가능합니다.

### 4. setup.sh 실행

```bash
bash setup.sh
```

자동으로 처리되는 항목:
- `~/.claude` → repo `.claude/` 디렉토리 심볼릭 링크 생성
- 기존 디렉토리가 있으면 먼저 삭제 필요 (스크립트가 안내)
- `.env` 없으면 `.env.example`에서 자동 복사 후 실제 값 입력 안내

연결 확인:
```bash
ls -la ~ | grep .claude
```

`lrwxrwxrwx ... .claude -> /path/to/claude-manager/.claude` 형태면 성공.

---

## 플러그인 추가

`.claude/settings.json`의 `enabledPlugins`에 추가:

```json
{
  "enabledPlugins": {
    "superpowers@claude-plugins-official": true,
    "notion@claude-plugins-official": true
  }
}
```

플러그인에 API 키 등 민감 정보가 필요하면 `.mcp.json.example`을 참고해서 `.mcp.json` 작성:
```bash
cp .mcp.json.example .mcp.json
# .mcp.json 편집 후 실제 키 입력
```

---

## MCP 서버 설정

`.mcp.json.example`을 복사해서 실제 값으로 채웁니다:

```bash
cp .mcp.json.example .mcp.json
```

`.mcp.json`은 gitignore 처리되어 있으므로 커밋되지 않습니다.

---

## 설정 동기화

변경사항 push:
```bash
git add .claude/settings.json
git commit -m "update settings"
git push
```

다른 머신에서 pull:
```bash
git pull
# 심볼릭 링크가 연결되어 있으면 자동으로 반영됨
```
