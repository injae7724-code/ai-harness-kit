# ai-harness-kit

AI 어시스턴트(Claude Code, Microsoft 365 Copilot, Gemini·Antigravity, Codex)에 공통으로 먹이는 규칙·지침·스킬 묶음이다. 개인정보는 모두 빼고 틀만 남겼다. 본인 값으로 채워서 쓴다.

## 구성

| 경로 | 내용 |
|---|---|
| AGENTS.md | 공통 규칙 템플릿(`{{...}}` 채우기) |
| CLAUDE.md, GEMINI.md | 도구별 차이만 |
| copilot/m365-instructions.md | M365 Copilot 맞춤 지침에 붙여넣는 압축 지침 |
| .agents/skills/ | 스킬 원본 3종(interview-me, deepen-prompt, orchestrator-mode) |
| docs/review-criteria.md | 문서·규칙·스킬 읽기 전용 검수 기준 |
| memory/lessons.md | 지적받은 실수 기록(규칙 승격 근거) |
| scripts/ | 스킬 연결(`link-skills.*`), 하네스 검증(`check-harness.ps1`) |
| .github/workflows/ | PR마다 하네스 검증 자동 실행 |

## 도구별 쓰는 법

1. **Codex·Antigravity**: AGENTS.md와 `.agents/skills/`를 바로 읽는다.
2. **Claude Code**: CLAUDE.md를 읽는다. 스킬은 `.agents/skills/`를 직접 읽지 않으므로 처음 한 번 연결한다. 스킬을 추가하면 다시 실행한다.
   - Windows: `powershell -ExecutionPolicy Bypass -File scripts\link-skills.ps1`
   - macOS·Linux: `sh scripts/link-skills.sh`
   - 모든 프로젝트에서 쓰려면 `-User`(또는 `--user`)를 붙여 `~/.claude/skills/`에 연결한다.
3. **Gemini CLI·웹**: GEMINI.md를 읽는다. 스킬은 SKILL.md를 직접 열어 절차를 따르게 한다. 웹·앱에 GitHub MCP Server가 연결돼 있으면 GitHub 작업은 그것을 우선 쓴다.
4. **Microsoft 365 Copilot**: `copilot/m365-instructions.md`의 본문을 맞춤 지침 또는 M365 Copilot 에이전트 지침 칸에 붙여넣는다. 상세 규칙이 필요하면 `AGENTS.md`를 OneDrive/SharePoint에 올려 Knowledge로 연결한다.

## 검증

규칙·스킬을 고친 뒤 실행한다. PR에서는 GitHub Actions가 같은 검사를 자동으로 돌린다.

- `pwsh scripts/check-harness.ps1` (Windows PowerShell 5.1이면 `powershell -ExecutionPolicy Bypass -File scripts\check-harness.ps1`)
- 검사 항목: 스킬 frontmatter·이름 중복, AGENTS.md 스킬 표 누락, 문서 안 깨진 경로, `memory/` frontmatter, 토큰·키 같은 비밀값 패턴, 아직 반영하지 않은 lessons(경고)

## 쓰기 전에

- `{{...}}` 자리를 채운다. 개인정보를 채운 복사본은 비공개로 둔다.
- 업무 소스·내부 자료를 넣는 도구는 조직 보안 정책이 허용한 것만 쓴다.

## 라이선스

MIT.

## 추천 외부 스킬

- [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) (MIT): 아키텍처·시퀀스·ER 등 다이어그램을 HTML/SVG로 만든다. 용량이 커서 이 레포에는 번들하지 않았다. 쓰려면 그 레포의 `skills/diagram-design` 폴더를 `.agents/skills/`로 복사하고 스킬 연결 스크립트를 다시 실행한다.
