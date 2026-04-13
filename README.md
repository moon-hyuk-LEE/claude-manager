# Claude Manager

개인 Claude Code 전역 설정 관리 repo입니다.

## 구조

```
claude-manager/
  .claude/                   # ~/.claude 심볼릭 링크 대상
    CLAUDE.md                # 전역 rules & 워크플로우
    .claudeignore
    settings.json            # 전역 설정 (plugins, statusLine 등)
    settings.local.json      # 머신별 오버라이드 (gitignore)
    skills/                  # 커스텀 skills
      python-convention/
      ts-convention/
      sync-mcp/
    rules/                   # 추가 rules (code-style 등)
  .codex/                    # ~/.codex 심볼릭 링크 대상
    AGENTS.md
    config.toml
  mcp-config.json            # MCP 서버 정의 (env var 참조, 커밋됨)
  .env.example               # 환경변수 템플릿
  .env                       # 실제 환경변수 (gitignore)
  scripts/
    setup.sh                 # 심볼릭 링크 생성 + MCP 등록
    add-mcp.sh               # mcp-config.json → ~/.claude.json 병합
    register-env.sh          # .env → Windows 환경변수 등록
  docs/shared/               # 공유 문서
  .gitignore                 # whitelist 방식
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

### 4. 환경변수 등록

`.env.example`을 `.env`로 복사 후 실제 값 입력:
```bash
cp .env.example .env
# .env 편집 후 실제 값 입력
```

Windows 사용자 환경변수로 등록 (Claude Code가 읽음):
```bash
bash scripts/register-env.sh
```

### 5. setup.sh 실행

```bash
bash scripts/setup.sh
```

자동으로 처리되는 항목:
- `~/.claude` → repo `.claude/` 심볼릭 링크 생성
- `~/.codex` → repo `.codex/` 심볼릭 링크 생성 (디렉토리 존재 시)
- `mcp-config.json`의 MCP 서버들을 `~/.claude.json`에 병합 (`add-mcp.sh` 호출)

연결 확인:
```bash
ls -la ~ | grep .claude
```

`lrwxrwxrwx ... .claude -> /path/to/claude-manager/.claude` 형태면 성공.

---

## MCP 서버 설정

`mcp-config.json`에 서버를 정의합니다. 환경변수는 `${VAR}` 형태로 참조합니다:

```json
{
  "mcpServers": {
    "notion": {
      "type": "stdio",
      "command": "npx.cmd",
      "args": ["-y", "@notionhq/notion-mcp-server"],
      "env": {
        "NOTION_TOKEN": "${NOTION_TOKEN}"
      }
    }
  }
}
```

`mcp-config.json`은 커밋됩니다. 실제 값은 `.env`에서 관리합니다.

등록 (`.env` 로드 후 `~/.claude.json`에 병합):
```bash
bash scripts/add-mcp.sh
```

---

## 플러그인 추가

`.claude/settings.json`의 `enabledPlugins`에 추가:

```json
{
  "enabledPlugins": {
    "superpowers@claude-plugins-official": true
  }
}
```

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
