# ai-harness-kit

AI 어시스턴트(Claude Code, GitHub Copilot, Gemini, Codex)에 공통으로 먹이는 규칙·지침·스킬 묶음이다. 개인정보는 모두 빼고 틀만 남겼다. 본인 값으로 채워서 쓴다.

## 구성

| 경로 | 내용 |
|---|---|
| AGENTS.md | 공통 규칙 템플릿(`{{...}}` 채우기) |
| CLAUDE.md, GEMINI.md | 도구별 차이만 |
| .github/copilot-instructions.md | Copilot용 압축 지침 |
| .claude/skills/ | 스킬 3종(interview-me, deepen-prompt, orchestrator-mode) |

## 도구별 쓰는 법

1. **Claude Code**: 레포 루트에서 실행하면 CLAUDE.md와 `.claude/skills/`를 읽는다.
2. **Copilot (VS Code)**: `.github/copilot-instructions.md`가 자동 적용된다. 최신 버전은 AGENTS.md와 스킬 폴더도 읽는다. 지원 여부는 버전과 조직 정책에 따라 다르니 확인한다.
3. **Gemini CLI**: GEMINI.md를 읽는다. 스킬은 SKILL.md를 직접 열어 절차를 따르게 한다.
4. **Codex**: AGENTS.md를 읽는다.

## 쓰기 전에

- `{{...}}` 자리를 채운다. 개인정보를 채운 복사본은 비공개로 둔다.
- 업무 소스·내부 자료를 넣는 도구는 조직 보안 정책이 허용한 것만 쓴다.

## 라이선스

MIT.

## 추천 외부 스킬

- [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) (MIT): 아키텍처·시퀀스·ER 등 다이어그램을 HTML/SVG로 만든다. 용량이 커서 이 레포에는 번들하지 않았다. 쓰려면 그 레포의 `skills/diagram-design` 폴더를 `.claude/skills/`로 복사한다.
