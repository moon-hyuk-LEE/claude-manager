# CLAUDE.md

## 공통 규칙

- 이미 읽은 파일은 **다시 확인하지 않는다.**
- 명령어 실행(서버 재시작, 마이그레이션, 스크립트 실행, git push 등) 전에 **반드시 사용자에게 먼저 확인**을 받는다. 자동으로 실행하지 않는다.
- 코드를 변경할 때는 **반드시 변경 이유와 내용을 주석으로 작성**후 사용자에게 승인을 받고 구현을 시작한다.
- 프로젝트 코드와 무관한 상태 관리용 폴더(로그, 캐시 등)는 **반드시 해당 경로의 `.gitignore`를 먼저 업데이트하고 사용자에게 승인을 받은 뒤 생성**한다.
- 사용자가 이미 설명한 내용을 **다시 반복하지 않는다.**
- `claude` CLI 명령어(예: `claude mcp`, `claude config` 등)를 안내할 때는 **반드시 context7로 Claude Code 공식문서를 먼저 확인**하고 알려준다.

## 공통 워크플로우

- 코드 작성 전 반드시 superpowers의 `brainstorming` → `writing-plans` → `test-driven-development` 순서를 따른다. 요청이 모호하거나 짧아도 brainstorming을 생략하지 않는다.
- .claude.json의 mcpServer의 변경이 생기면 **반드시 sync-mcp skill을 사용한다.**