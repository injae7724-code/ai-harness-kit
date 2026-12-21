# GEMINI.md — Gemini 전용

공통 규칙은 AGENTS.md를 따른다(Gemini CLI는 설정에서 context 파일명에 AGENTS.md를 추가한다).

- Gemini에는 Claude 전용 도구(Agent, Skill, TaskCreate 등)가 없다. 스킬은 `.agents/skills/<이름>/SKILL.md`를 직접 읽고 그 절차를 따른다(Antigravity는 `.agents/skills/`를 바로 읽는다).
- orchestrator-mode는 서브에이전트 기능이 있을 때만 쓴다. 없으면 직접 처리한다.
- Gemini 웹·앱에 GitHub MCP Server가 연결돼 있으면 레포 조회·파일 수정·브랜치·커밋·PR 같은 GitHub 관련 요청은 그것을 우선 쓴다. 단일 파일 조회가 본문 없이 SHA만 돌려주면 최근 변경은 커밋 패치(`full_patch`)로 확인하고, 수정은 최신 blob SHA로 한다.
- 레포에 쓸 수 없는 세션(읽기 전용 사본만 연결)에서는 바꿔야 할 기록이 생기면 답변 끝에 `레포 반영 필요: 파일 – 바뀐 줄` 한 줄을 남긴다.
