# v2 설치 & 사용 가이드

---

## 사전 준비

| 도구 | 확인 | 설치 |
|---|---|---|
| Claude Code CLI | `claude --version` | https://claude.ai/claude-code |
| Pandoc ≥2.19 | `pandoc --version` | `brew install pandoc` / `apt install pandoc` |
| Python 3.8+ | `python3 --version` | 기본 설치 |

---

## 설치

### 원클릭 (권장)

```bash
tar -xzf resume-reviewer-agent-v2.tar.gz
cd resume-reviewer-agent-v2
./install.sh
```

이 스크립트가 다음을 수행합니다:
- 의존성 (claude/pandoc/python3) 존재 확인
- Pandoc 버전 (≥2.19) 체크
- 7개 에이전트를 `~/.claude/agents/`로 복사
- `scripts/*.sh`, `scripts/*.py`, `viewer/*.sh` 실행 권한 부여

### 수동 설치

```bash
mkdir -p ~/.claude/agents
cp v2/agents/*.md ~/.claude/agents/
cp v2/coordinator/*.md ~/.claude/agents/
chmod +x scripts/review-resume.sh scripts/progress-monitor.py viewer/gen-index.sh
```

복사 대상 파일 (총 7개):
- `resume-reviewer-coordinator.md`
- `resume-prescan-extractor.md`
- `korean-language-linter.md`
- `company-stack-mapper.md`
- `jd-analyzer.md`
- `resume-reviewer-judge.md`
- `critic-verifier.md`

---

## 사용법

### 모든 기능 (권장 단일 명령)

```bash
./scripts/review-resume.sh --full <resume_path>
./scripts/review-resume.sh --full <resume_path> --jd <jd_path>
```

`--full`은 `tier=ranked` + 모든 기능을 활성화하는 편의 단축키입니다 (Blind 2026 40+ 회사 매칭 포함).

### Tier 세부 제어

```bash
./scripts/review-resume.sh <resume_path> --tier bigtech   # 네카라쿠배토 5사
./scripts/review-resume.sh <resume_path> --tier midtier   # 7 카테고리
./scripts/review-resume.sh <resume_path> --tier both      # bigtech + midtier 동시
./scripts/review-resume.sh <resume_path> --tier ranked    # Blind 2026 tier-ranking (40+ 회사)
```

### Experience Level 강제 지정

연차는 prescan 결과에서 자동 감지됩니다. 수동 지정:

```bash
./scripts/review-resume.sh <resume_path> --junior    # junior-rubric.md (0-2yr 기준)
./scripts/review-resume.sh <resume_path> --mid       # mid-rubric (3-7yr 기준)
./scripts/review-resume.sh <resume_path> --senior    # senior-rubric.md (8yr+ 기준)
./scripts/review-resume.sh <resume_path> --no-junior # 자동 junior 감지 억제
```

### JD 매칭

```bash
./scripts/review-resume.sh <resume_path> --jd ~/jd.txt          # 파일 경로
./scripts/review-resume.sh <resume_path> --jd "JD 텍스트 직접"   # 텍스트 직접 입력
```

JD mode 활성화 시 Wave A에 `jd-analyzer`가 4번째 병렬 에이전트로 추가되고, judge Section 7에 JD 매칭 리포트(필수 자격 매칭, 우대 사항 매칭률, 경력 연수 gap, 도메인 일치도)가 출력됩니다.

### 조합 예시

```bash
./scripts/review-resume.sh <resume_path> --tier bigtech --senior --jd ~/jd.txt
./scripts/review-resume.sh --full ~/resume.md --jd ~/jd.txt
./scripts/review-resume.sh ~/resume.md --full   # 옵션 순서 무관
```

### 결과 관리

```bash
./scripts/review-resume.sh --list     # 과거 리뷰 목록
./scripts/review-resume.sh --clean    # 과거 리뷰 삭제 (확인 프롬프트)
./scripts/review-resume.sh --help     # 사용법 출력
```

---

## 진행 상황 표시

실행 중 실시간으로 agent 단계별 진행 표시 (`scripts/progress-monitor.py`):

```
[00:00] 🚀 이력서 검수 시작
[00:02] → 🎯 Coordinator 시작
⠙ [00:12] 📋 Prescan + 🇰🇷 한국어 검토 + 🏢 회사 매핑 실행 중
[00:28] ✓ 📋 Prescan 완료 (24s)
[00:35] → 📝 JD 분석 완료 (31s)
[00:42] → ⚖️  Judge (Opus) 시작
⠸ [02:13] ⚖️  Judge (Opus) 실행 중
[03:19] ✓ ⚖️  Judge 완료 (157s)
[03:20] → ✅ Critic 시작
[03:48] ✓ ✅ Critic 완료 (29s)

🎉 완료 (3분 48초, 6개 agent 실행)
```

Claude Code 버전이 stream-json 미지원 시 간단 스피너로 폴백합니다.

---

## 출력 구조

```
reviews/20260415-010100-abc12345/
├── resume.md              # 원본 복사
├── final-report.md        # 9섹션 리포트
├── report.html            # Pandoc 렌더링 (인터랙티브)
├── viewer.js              # severity filter, collapsible, P0 복사
└── claude-stderr.log      # stderr (디버그용)
```

### 9섹션 구성

| # | 섹션 | 설명 |
|---|------|------|
| 1 | Verdict & Pre-commitment Predictions | HIRE/PASS/REJECT + 예측 tri-state |
| 2 | 3초/30초/3분 필터 시뮬레이션 | 단계별 서류 통과 시뮬레이션 |
| 3 | Findings | 강점 ≤3 / CRITICAL / MAJOR / MINOR |
| 4 | Gap & Trim | 보완 필요 항목 |
| 5 | 표현·정량 감사 | 허세어 + Google XYZ 포맷 감사 |
| 6 | STAR-L Matrix | 경험 서술 구조 분석 |
| 7 | 회사 매칭 | tier=ranked 시 Blind 2026 40+ 회사; --jd 시 JD 매칭 리포트 포함 |
| 8 | Open Questions + Action Plan | P0/P1/P2 우선순위 |
| 9 | 한국어 서술 검토 | 맥락/문맥/단어 + denylist 이력 |

---

## 에이전트별 상세

| Agent | 역할 | 출력 |
|---|---|---|
| resume-reviewer-coordinator | tier/level 자동 결정, Wave 디스패치, retry 제어 | - |
| resume-prescan-extractor | 허세어/PII/연차/스택 추출 (`career_changer`, `total_career_years`) | prescan.schema.json |
| korean-language-linter | 격식체/조사/어미 검토 (기술어 denylist 보호, severity=MINOR only) | ko-lang.schema.json |
| company-stack-mapper | 스택 → 회사 rubric 인디케이터 (alias 지원, `tier=ranked` enum) | mapper.schema.json |
| jd-analyzer | JD에서 must_have/nice_to_have/company_slug 추출 | jd.schema.json |
| resume-reviewer-judge | 6-phase 통합 판단, 9섹션 리포트 생성 | final-report.schema.json |
| critic-verifier | 20 rules 계약 검증, 실패 시 retry_targets[] 반환 (max 2회) | - |

---

## 검증

```bash
# 1. 의존성 확인
claude --version && pandoc --version && python3 --version

# 2. 에이전트 설치 확인 (7개 나오면 정상)
ls ~/.claude/agents/ | grep -E "resume-reviewer|jd-analyzer|korean-language|company-stack|critic-verifier"

# 3. 스크립트 권한 확인 (모두 -rwxr-xr-x)
ls -la scripts/review-resume.sh scripts/progress-monitor.py viewer/gen-index.sh

# 4. 간단 테스트
./scripts/review-resume.sh --help
```

---

## 비용 안내

사용자 본인의 Anthropic API 키로 과금됩니다 (Claude Code CLI가 관리).

| 모드 | 대략 비용 |
|---|---|
| 기본 (tier=auto) | ~$0.15–0.25 |
| --full (tier=ranked) | ~$0.30–0.50 |
| --full --jd | ~$0.35–0.60 |

Opus (judge + critic)가 약 70%, Sonnet (coordinator + linter) 약 20%, Haiku (prescan + mapper + jd-analyzer) 약 10% 비중.

---

## 문제 해결

| 증상 | 해결 |
|---|---|
| `claude: command not found` | Claude Code CLI 설치 확인 |
| `pandoc: command not found` | `brew install pandoc` 또는 `apt install pandoc` |
| Pandoc `--embed-resources` 오류 | Pandoc v2.19 이상 필요 |
| `python3: command not found` | Python 3.8+ 설치 필요 |
| 에이전트 인식 안 됨 | `./install.sh` 재실행; `ls ~/.claude/agents/ \| grep resume` 확인 |
| 한글 폰트 깨짐 | Linux: `apt install fonts-noto-cjk` |
| Clipboard 복사 실패 | `file://` 환경 제약 — 수동 선택 복사 |
| 진행 표시 안 보임 | claude 구버전 — text 모드로 자동 폴백 (스피너만 표시) |
| 타임아웃 발생 | `CLAUDE_TIMEOUT=1200 ./scripts/review-resume.sh ...` 로 증가 |
| sandbox 파일 접근 불가 | 이력서 파일을 프로젝트 디렉토리 내부로 복사하거나 스크립트가 자동 복사 |
| critic-verifier 반복 실패 | max 2회 후 graceful degradation 종료. `failures[]` 목록으로 위반 rule 확인 |
| --senior/--junior 무시됨 | coordinator에 플래그가 전달되었는지 `claude-stderr.log` 확인 |
| jd-analyzer 미실행 | `--jd` 플래그 또는 JD 텍스트 누락 확인 |
| tier-ranking 결과 없음 | `--full` 또는 `--tier ranked` 필요; 기본 tier=auto는 ranked 미포함 |

---

## 보안 / 개인정보

- 모든 데이터 로컬 저장 (외부 서버 없음)
- `reviews/` 디렉토리는 `.gitignore` 포함
- 이력서 내용은 Anthropic API로 전송됨 (Anthropic 데이터 처리 정책 적용)
- API 키는 Claude Code CLI가 관리, 본 시스템은 저장하지 않음

---

## v2.0 → v2.1 마이그레이션

v2.0 설치가 있는 경우 `./install.sh` 재실행으로 충분합니다. 추가 사항:
- `jd-analyzer.md` 신규 복사
- `senior-rubric.md`, `junior-rubric.md`, `tier-ranking-2026.md`, `company-aliases.md` rubrics 경로 업데이트
- `mapper.schema.json`, `jd.schema.json` contracts 경로 업데이트

v1 에이전트(`legacy/`)는 영향 없이 그대로 사용 가능합니다.
