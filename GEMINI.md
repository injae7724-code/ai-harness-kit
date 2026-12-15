# GEMINI.md — Gemini 전용

공통 규칙은 AGENTS.md를 따른다(Gemini CLI는 설정에서 context 파일명에 AGENTS.md를 추가한다).

- Gemini에는 Claude 전용 도구(Agent, Skill, TaskCreate 등)가 없다. 스킬은 `.claude/skills/<이름>/SKILL.md`를 직접 읽고 그 절차를 따른다.
- orchestrator-mode는 서브에이전트 기능이 있을 때만 쓴다. 없으면 직접 처리한다.
