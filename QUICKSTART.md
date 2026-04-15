# Quick Start — Resume Reviewer Local MVP

## 3분 설치

```bash
# 1. 압축 해제
tar -xzf resume-reviewer-mvp.tar.gz
cd resume-reviewer-agent

# 2. 원클릭 설치
./install.sh

# 3. 이력서 리뷰 실행
./scripts/review-resume.sh ~/Downloads/my-resume.md
```

브라우저가 자동으로 열리며 `reviews/{timestamp}/report.html`에 결과가 저장됩니다.

---

## 필수 요구사항

| 도구 | 확인 | 설치 |
|---|---|---|
| **Claude Code CLI** | `claude --version` | https://claude.ai/claude-code |
| **Pandoc** (≥2.19) | `pandoc --version` | `brew install pandoc` · `apt install pandoc` · `choco install pandoc` |
| **Python 3** | `python3 --version` | 기본 설치 (macOS/Linux) |

---

## 주요 명령

```bash
# 🎯 한 번에 모든 기능 활성화 (권장)
./scripts/review-resume.sh my-resume.md --full

# --full + JD (가장 포괄적)
./scripts/review-resume.sh my-resume.md --full --jd ~/jd.txt

# 기본 (tier=auto, level=auto)
./scripts/review-resume.sh my-resume.md

# 시니어 + bigtech 타겟
./scripts/review-resume.sh my-resume.md --tier bigtech --senior

# JD 기반 매칭
./scripts/review-resume.sh my-resume.md --jd ~/Downloads/jd.txt

# 전체 티어 (Blind 2026 40+개 회사)
./scripts/review-resume.sh my-resume.md --tier ranked

# 주니어 억제 (career-changer 등)
./scripts/review-resume.sh my-resume.md --no-junior

# 과거 리뷰 목록
./scripts/review-resume.sh --list

# 과거 리뷰 삭제 (확인 프롬프트)
./scripts/review-resume.sh --clean
```

---

## 결과 구조

```
reviews/
└── 20260414-153022-a1b2c3d4/
    ├── resume.md              # 원본 이력서 복사
    ├── final-report.md        # 9섹션 markdown 결과
    ├── report.html            # 단일 이식성 HTML (오프라인 가능)
    └── viewer.js              # 인터랙티브 뷰어 (severity 필터, collapsible, P0 복사)
```

`reviews/index.html`에서 모든 과거 리뷰 카드 목록을 볼 수 있습니다.

---

## 결과 화면 기능

- 📊 **Severity 필터 pills**: CRITICAL / MAJOR / MINOR / 강점 토글
- 📂 **Collapsible 섹션**: 9섹션 각각 접기/펼치기 (localStorage 유지)
- ✅ **P0/P1/P2 체크리스트**: 액션 아이템 체크박스 + "P0 전체 복사" 버튼
- 📋 **코드 블록 복사 버튼**: Before/After 예시 즉시 복사
- 🔗 **Line-ref 모노스페이스 칩**: `L.42-45` 스타일 시각화
- 🌓 **다크모드 자동 대응** (OS 설정 감지)
- 🖨️ **프린트/PDF 최적화**

---

## 디렉토리 구조

```
resume-reviewer-agent/
├── install.sh                           # 원클릭 설치
├── QUICKSTART.md                        # 이 문서
├── README_LOCAL_MVP.md                  # 상세 가이드
├── AGENTS_V2_PLAN.md                    # 설계 합의 문서
├── PRD_AND_WORK_PLAN.md                 # 제품 요구사항 + 작업 계획
├── scripts/
│   ├── review-resume.sh                 # 메인 실행 스크립트
│   └── prompt-template.md               # Claude Code 프롬프트 템플릿
├── viewer/
│   ├── style.css                        # Pandoc 테마 (한글/다크/프린트)
│   ├── viewer.js                        # 인터랙티브 뷰어 (vanilla JS)
│   ├── gen-index.sh                     # 리뷰 이력 인덱스 생성기
│   ├── index-template.html              # 정적 인덱스 템플릿
│   └── README.md                        # 뷰어 문서
└── v2/
    ├── README.md                        # v2 아키텍처 개요
    ├── INSTALL_V2.md                    # v2 수동 설치 가이드
    ├── coordinator/
    │   └── resume-reviewer-coordinator.md  # DAG 디스패처 (Sonnet)
    ├── agents/
    │   ├── resume-reviewer-judge.md        # 판단 엔진 (Opus, 9섹션 출력)
    │   ├── resume-prescan-extractor.md     # 기계적 추출 (Haiku)
    │   ├── korean-language-linter.md       # 한국어 검토 (Sonnet)
    │   ├── company-stack-mapper.md         # 회사-스택 매핑 (Haiku)
    │   ├── jd-analyzer.md                  # JD 분석 (Haiku)
    │   └── critic-verifier.md              # 계약 검증 (Opus)
    ├── rubrics/
    │   ├── tier-ranking-2026.md            # Blind 2026 전체 tier (40+ 회사)
    │   ├── bigtech-rubric.md               # 1티어 (네카라쿠배당토)
    │   ├── midtier-rubric.md               # 2티어 (7 카테고리)
    │   ├── junior-rubric.md                # 주니어 (0-2yr)
    │   ├── senior-rubric.md                # 시니어 (8yr+)
    │   ├── company-aliases.md              # 계열사 slug 분리
    │   ├── tech-term-denylist.md           # 한국어 linter 보호 용어
    │   └── korean-register-guide.md        # 격식/평어체 가이드
    └── contracts/
        ├── prescan.schema.json
        ├── ko-lang.schema.json
        ├── mapper.schema.json
        ├── jd.schema.json
        └── final-report.schema.json
```

---

## 문제 해결

| 증상 | 해결 |
|---|---|
| `claude: command not found` | https://claude.ai/claude-code 에서 설치 |
| `pandoc: command not found` | `brew install pandoc` |
| HTML 한글 깨짐 | macOS 기본, Linux: `apt install fonts-noto-cjk` |
| 에이전트 인식 안 됨 | `./install.sh` 재실행, `ls ~/.claude/agents/ \| grep resume` |
| Clipboard 복사 실패 | `file://` 환경 제약 — 수동 선택 복사 |
| 리뷰가 너무 오래 걸림 | 기본 타임아웃 600s. 환경변수 `CLAUDE_TIMEOUT=1200`로 증가 가능 |

---

## 비용 안내

사용자 본인의 Anthropic API 키로 과금됩니다.

| 에이전트 | 모델 | 대략 비중 |
|---|---|---|
| Judge / Critic | Opus 4.6 | 70% |
| Coordinator / Korean Linter | Sonnet 4.6 | 20% |
| Prescan / Mapper / JD Analyzer | Haiku 4.5 | 10% |

**이력서 1건 검수**: 약 $0.15 ~ $0.40 (이력서 길이 + retry 횟수에 따라 변동).

---

## 보안 / 개인정보

- 모든 데이터는 로컬에만 저장 (외부 업로드 없음)
- `reviews/` 디렉토리는 `.gitignore`에 등록됨
- 이력서 내용은 Anthropic API로 전송됨 (Anthropic 데이터 처리 정책 적용)
- API 키는 Claude Code CLI 자체가 관리 (본 MVP는 키를 저장하지 않음)

---

## 상세 문서

- [README_LOCAL_MVP.md](README_LOCAL_MVP.md) — 전체 사용 가이드
- [AGENTS_V2_PLAN.md](AGENTS_V2_PLAN.md) — v2 아키텍처 설계 문서
- [PRD_AND_WORK_PLAN.md](PRD_AND_WORK_PLAN.md) — 제품 요구사항 및 작업 계획
- [v2/README.md](v2/README.md) — v2 시스템 개요
- [viewer/README.md](viewer/README.md) — 뷰어 커스터마이징 가이드
