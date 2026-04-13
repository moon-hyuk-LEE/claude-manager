---
name: sync-mcp
description: ~/.claude.json의 mcpServer가 새로 등록되면 실행한다. .cluade.json과 mcp-config.json을 동기화한다.
user-invocable: true
---

## 트리거

- 사용자가 `/sync-mcp` 실행
- 새 MCP가 `~/.claude.json`에 추가됐다고 언급할 때

## 실행 순서

### 1. 비교 스크립트 실행

```bash
bash ~/.claude/skills/sync-mcp/scripts/check-mcp.sh <REPO_ROOT>
```

`<REPO_ROOT>`는 현재 작업 디렉토리(claude-manager repo 루트)로 지정한다.

### 2. 결과 해석

- **누락된 MCP 없음** → "모두 동기화되어 있습니다" 안내 후 종료
- **누락 항목 있음** → 3번으로 진행
- **잉여 항목 있음** → 사용자에게 알리고 삭제 여부 확인

### 3. 누락 MCP 처리 (항목마다 반복)

각 누락 MCP에 대해:

**a. `mcp-config.json` 추가**
- `~/.claude.json`에서 해당 MCP의 설정을 읽는다
- env 값 중 민감한 값(토큰, 패스워드, 시크릿 등)은 `${VAR_NAME}` 플레이스홀더로 교체
- `mcp-config.json`의 `mcpServers`에 추가

**b. `.env.example` 추가**
- 스크립트 출력에서 `[.env.example 누락]`으로 표시된 env 키를 `.env.example`에 추가
- 값은 비워둔다 (키만)

**c. `.env` 추가**
- 누락된 env 키마다 사용자에게 실제 값을 질문
- 입력받은 값을 `.env`에 추가

### 4. 완료 후 안내

모든 항목 처리 후:
- 변경된 파일 목록 요약
- `scripts/add-mcp.sh`를 실행해 `~/.claude.json`에 반영하도록 안내
