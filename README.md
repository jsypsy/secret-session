# secret-session

끄면 기록이 사라지는 Claude Code 시크릿 세션. (Windows)

## 설치

Claude Code 안에서:

```
/plugin marketplace add https://github.com/jsypsy/secret-session.git
/plugin install secret-session@secret-session
/reload-plugins
/secret-setup
```

터미널을 새로 열고 `claude-secret` 실행.

## 동작

- 기존 메모리, CLAUDE.md, 스킬, MCP 는 **읽기만 함** (원본에 쓰지 않음)
- 세션 중 대화 기록, 메모리 추가/수정은 **안 남음** (종료 시 삭제)

## 주의

- 수정한 파일, 커밋, 외부로 보낸 내용은 남는다.
- 실행이 막히면: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`
