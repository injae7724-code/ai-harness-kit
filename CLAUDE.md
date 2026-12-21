# CLAUDE.md — Claude Code 전용

@AGENTS.md

공통 규칙은 AGENTS.md가 원본이다. 이 파일에는 Claude Code에만 해당하는 내용만 둔다.

## 스킬 연결

- Claude Code는 `.agents/skills/`를 직접 읽지 않는다. 처음 한 번 `scripts/link-skills.ps1`(Windows) 또는 `scripts/link-skills.sh`(macOS·Linux)를 실행해 `.claude/skills/`에 링크를 만든다. 스킬을 추가하면 다시 실행한다.

## 위임

- orchestrator-mode는 사용자가 지휘자 모드·위임·병렬 처리·독립 검증을 요청할 때만 적용한다. 요청이 없으면 직접 처리한다.
