# Contributing

이 프로젝트에 기여해주셔서 감사합니다!

## 기여 방법

### 🐛 버그 리포트

[GitHub Issues](../../issues)에 다음 정보 포함:
- 재현 단계
- 예상 동작 vs 실제 동작
- 환경 정보 (macOS/Linux, Claude Code 버전, Pandoc 버전)
- 관련 `reviews/{run_id}/claude-stderr.log` 내용 (PII 제거 후)

### 💡 기능 제안

[GitHub Discussions](../../discussions)에 제안:
- 어떤 문제를 해결하는지
- 현재 시스템의 제약
- 제안하는 접근 방식

### 🔧 PR 제출

1. 프로젝트 fork
2. 기능 브랜치 생성: `git checkout -b feature/my-feature`
3. 변경 사항 커밋: `git commit -m "feat: add X feature"`
4. 브랜치 push: `git push origin feature/my-feature`
5. PR 생성 + 상세 설명

## 개발 원칙

### 에이전트 추가/수정

- **판단 에이전트** (judge/critic)는 Opus, **기계적 작업**은 Haiku
- 새 에이전트는 `disallowedTools: Write, Edit` 기본 (READ-ONLY)
- JSON Schema 계약 정의 → `v2/contracts/`

### Rubric 추가/수정

- 회사 추가 시 `v2/rubrics/tier-ranking-2026.md` + `company-stack-mapper.md` 동시 업데이트
- 기술 용어는 `tech-term-denylist.md`에 추가하여 한국어 linter로부터 보호

### CSS/JS 수정

- CSS 변수 (`--accent`, `--bg` 등) 사용, 하드코딩 색상 금지
- 다크모드 대응 필수 (`@media (prefers-color-scheme: dark)`)
- WCAG AA contrast 유지

### 테스트

- `bash -n scripts/review-resume.sh` syntax check
- `python3 -c "import ast; ast.parse(open('scripts/progress-monitor.py').read())"` Python check
- `node -c viewer/viewer.js` JS check
- 실제 이력서로 전체 파이프라인 수동 테스트 (`./scripts/review-resume.sh --full <resume.md>`)

## 커밋 컨벤션

```
feat: 새 기능
fix: 버그 수정
docs: 문서
style: 포맷팅 (기능 변화 없음)
refactor: 리팩토링
test: 테스트 추가/수정
chore: 빌드/설정/유지보수
```

예시:
```
feat(rubric): add 두나무 bigtech tier matching signals
fix(viewer): TOC newline wrapping breaks link alignment
docs(README): update --full flag description
```

## Code of Conduct

- 모든 참여자를 존중합니다
- 건설적인 피드백을 주고받습니다
- 개인 공격, 차별 표현 금지
- 의견 불일치는 근거 기반 토론으로 해결

## 라이선스

기여된 코드는 MIT License로 배포됩니다. PR 제출 = MIT License 동의.
