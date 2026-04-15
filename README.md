# Resume Reviewer Agent

> 한국 IT 백엔드 개발자 이력서 자동 검수 시스템
> Claude Code 기반 멀티 에이전트 파이프라인 · 로컬 실행 · 인터랙티브 HTML 리포트

[![Claude Code](https://img.shields.io/badge/Claude_Code-Compatible-7c3aed)](https://claude.com/claude-code)
[![Opus 4.6](https://img.shields.io/badge/Claude-Opus_4.6-ff6600)](https://www.anthropic.com)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![한국어](https://img.shields.io/badge/Korean-Specialized-blue)]()

---

## 🎯 무엇을 하나?

**3초·30초·3분 채용 현장 시뮬레이션**과 **Blind 2026 Tier 기반 40+ 기업 매칭**을 수행하는 한국 IT 백엔드 이력서 검수 시스템입니다.

```bash
./scripts/review-resume.sh --full ~/my-resume.md
```

위 한 줄로:
- ✅ Blind 2026 전체 tier **40+ 회사별 매칭 점수** (네이버/카카오/쿠팡/토스/당근/두나무/카카오뱅크/삼성SDS/현대오토에버 등)
- ✅ 3초/30초/3분 **채용 필터 시뮬레이션**
- ✅ **9-section 통합 리포트** (Findings/Gap/STAR-L/회사매칭/Action Plan)
- ✅ 한국어 **맥락·문맥·단어 선정** 리뷰 (기술어 denylist 보호)
- ✅ **연차별 자동 라우팅** (junior / mid / senior)
- ✅ 인터랙티브 **HTML 뷰어** (severity filter, collapsible, 다크모드)

---

## 📦 Quick Start (3분)

```bash
# 1. 압축 해제 or git clone
git clone <this-repo> resume-reviewer-agent
cd resume-reviewer-agent

# 2. 원클릭 설치
./install.sh

# 3. 이력서 리뷰 실행
./scripts/review-resume.sh --full ~/Downloads/my-resume.md
```

**사전 요구사항**:
- [Claude Code CLI](https://claude.com/claude-code)
- [Pandoc ≥ 2.19](https://pandoc.org)
- Python 3.8+ (macOS/Linux 기본 설치됨)

상세 사용법: [QUICKSTART.md](QUICKSTART.md) · [README_LOCAL_MVP.md](README_LOCAL_MVP.md)

---

## ✨ 주요 기능

### 🎯 IT 회사별 매칭

| 모드 | 대상 | 회사 수 |
|---|---|---|
| `--tier bigtech` | 1티어 (네카라쿠배당토) | 5 |
| `--tier midtier` | 2티어 카테고리 | 7 카테고리 |
| `--tier ranked` | Blind 2026 전체 | 40+ (SS~F tier) |
| `--full` | ranked + 모든 기능 | 권장 |

### 📝 9-Section 리포트

1. **Verdict** — REJECT/REVISE/ACCEPT-WITH-RESERVATIONS/ACCEPT + 사전 예측 적중률
2. **3단계 필터** — 3초(스크리닝) / 30초(팀리드) / 3분(면접관)
3. **Findings** — 강점(≤3) / CRITICAL / MAJOR / MINOR (각각 line_ref + before/after + 면접 공격 질문)
4. **Gap & Trim** — 없는 것 / 빼야 할 것
5. **표현·정량 감사** — 허세어 카운트 + Google XYZ 등급
6. **STAR-L Matrix** — 프로젝트별 분해
7. **회사 매칭 테이블** — Blind 2026 tier별 점수 + 근거 라인
8. **Open Questions & P0/P1/P2 Action Plan**
9. **한국어 서술 검토** — 맥락/문맥/단어 선정 + 기술어 denylist 이력

### 👥 연차별 평가

| 연차 | Level | Rubric |
|---|---|---|
| 0~2년 | junior | 학습 궤적, CS 체화, 프로젝트 완결성 |
| 3~7년 | mid | bigtech / midtier (6-phase 풀 평가) |
| 8년+ | senior | 리더십·아키텍처·멘토링 (IC-track carve-out) |

수동 override: `--junior` / `--mid` / `--senior` / `--no-junior`

### 📋 JD 매칭 (선택)

```bash
./scripts/review-resume.sh --full my-resume.md --jd ~/jd.txt
```

채용 공고에서 must_have / nice_to_have / 연차 gap / 스택 gap 분석.

### 🛡️ 한국어 리뷰 가드레일

- **기술어 50+ 보호**: 샤딩/배포/릴리즈/Kafka/MSA/N+1 등 절대 수정 금지
- **Advisory only**: 판단 에이전트 veto 권한 유지
- **Severity cap**: MINOR만 허용

---

## 🏗️ 아키텍처

```
user → review-resume.sh (shell) → claude -p (stream-json)
                                       │
                                       ▼
                    ┌──────────────────────────────┐
                    │ resume-reviewer-coordinator  │ Sonnet
                    │ (tier/level 자동 감지)        │
                    └──────────────┬───────────────┘
                                   │ Wave A 병렬
             ┌─────────────┬───────┼────────┬────────────┐
             ▼             ▼       ▼        ▼            ▼
        [prescan]  [ko-linter] [mapper] [jd-anal]  
         Haiku       Sonnet     Haiku     Haiku (opt)
             └─────────────┴───────┬────────┴────────────┘
                                   ▼ barrier
                    ┌──────────────────────────────┐
                    │ resume-reviewer-judge        │ Opus
                    │ (6-phase, 9-section 리포트)   │
                    └──────────────┬───────────────┘
                                   ▼
                    ┌──────────────────────────────┐
                    │ critic-verifier              │ Opus
                    │ (20 rules 계약 검증, max 2 iter) │
                    └──────────────┬───────────────┘
                            pass   │   fail → 재시도
                                   ▼
                      Final Report (9-section)
                                   │
                                   ▼
                         pandoc + post-process
                                   │
                                   ▼
                         report.html (interactive)
```

### 에이전트 모델 티어링

| Agent | 모델 | 역할 |
|---|---|---|
| coordinator | Sonnet | DAG 디스패치 |
| prescan-extractor | Haiku | 기계적 추출 |
| korean-language-linter | Sonnet | 언어 검토 |
| company-stack-mapper | Haiku | 매핑 |
| jd-analyzer | Haiku | JD 분석 |
| **resume-reviewer-judge** | **Opus** | 통합 판단 (6-phase) |
| **critic-verifier** | **Opus** | 계약 검증 |

---

## 💰 비용 & 성능

| 구분 | 값 |
|---|---|
| 이력서 1건 검수 (기본) | ~$0.40 |
| 이력서 1건 검수 (--full) | ~$0.45 |
| 평균 실행 시간 (--full) | 4-8분 |
| v1 모놀리식 대비 | -25~33% 비용, -50% 시간 |

**모델별 비용 비중** (`--full`):
- Opus (judge + critic): 70%
- Sonnet (coordinator + linter): 20%
- Haiku (prescan + mapper + jd): 10%

---

## 🖥️ 리포트 뷰어

HTML 리포트는 Pandoc 생성 + 커스텀 CSS + 인터랙티브 JS 포함 **단일 파일** (embed-resources):

- 🎨 **Slate/Indigo 테마** · 자동 다크모드
- 📑 **Sticky TOC** + scrollspy 활성 섹션 하이라이트
- 🏷️ **Severity Filter Pills** (🔴 CRITICAL / 🟠 MAJOR / 🟡 MINOR / ✅ 강점) + 개수 뱃지
- 📂 **Collapsible Sections** (localStorage 유지)
- ✅ **P0/P1/P2 체크리스트** + 복사 버튼
- 🔗 **Line-ref 모노스페이스 칩** (`L.42-45`)
- 📋 **Before/After 뱃지** (코드 블록에 자동 부착)
- ⚡ **Responsive** · 프린트 최적화 · WCAG AA 대응

---

## 📂 파일 구조

```
resume-reviewer-agent/
├── install.sh                          # 원클릭 설치
├── QUICKSTART.md                       # 3분 설치
├── README_LOCAL_MVP.md                 # 상세 사용
├── DEVELOPMENT_REPORT.md               # 개발 전 과정 문서
├── scripts/
│   ├── review-resume.sh                # 메인 실행
│   ├── prompt-template.md              # Claude 프롬프트
│   └── progress-monitor.py             # 진행 표시
├── viewer/
│   ├── style.css                       # 테마
│   ├── viewer.js                       # 인터랙션
│   ├── gen-index.sh                    # 리뷰 인덱스
│   ├── index-template.html
│   └── README.md
└── v2/
    ├── README.md                       # 아키텍처 개요
    ├── INSTALL_V2.md                   # 수동 설치
    ├── coordinator/                    # DAG 디스패처
    ├── agents/ (6)                     # Wave A~C 에이전트
    ├── rubrics/ (9)                    # 평가 기준 문서
    └── contracts/ (5)                  # JSON Schema
```

---

## 🔒 보안 & 개인정보

- ✅ **모든 처리 로컬**: 외부 서버 업로드 없음
- ✅ **API 통신**: Claude Code CLI가 Anthropic API 호출 (사용자 자체 구독)
- ✅ **PII 보호**: 이력서 내용은 로컬 디렉토리에만 저장
- ✅ **`.gitignore`**: `reviews/` 자동 제외
- ⚠️ **한국 개보법**: 이력서 ≠ 3자 정보 처리 → 사용자 본인 이력서 검수 권장

---

## 📖 문서

| 문서 | 내용 |
|---|---|
| [QUICKSTART.md](QUICKSTART.md) | 3분 설치 + 사용 가이드 |
| [README_LOCAL_MVP.md](README_LOCAL_MVP.md) | 전체 옵션 + 문제 해결 |
| [DEVELOPMENT_REPORT.md](DEVELOPMENT_REPORT.md) | 개발 과정 + 요구 명세 + 아키텍처 상세 |
| [v2/README.md](v2/README.md) | v2 아키텍처 개요 |
| [v2/INSTALL_V2.md](v2/INSTALL_V2.md) | 수동 설치 |
| [viewer/README.md](viewer/README.md) | 뷰어 커스터마이징 |

---

## 🤝 기여

이 프로젝트는 오픈소스로 공유됩니다. 개선 제안/버그 리포트/PR 모두 환영합니다.

- **버그 리포트**: GitHub Issues
- **기능 요청**: Discussions
- **PR**: fork → branch → PR with description

기여 가이드: [CONTRIBUTING.md](CONTRIBUTING.md)

---

## 🗺️ 로드맵

### v2.2 (단기)
- [ ] PDF/HWP/DOCX 입력 지원
- [ ] 사용자 지정 회사 목록 (runtime rubric override)
- [ ] 포트폴리오 GitHub auto-fetch

### v2.3 (중기)
- [ ] 프론트엔드/풀스택 이력서 rubric 분리
- [ ] 연봉 밴드 overlay (tier-ranking 연동)
- [ ] 다중 이력서 A/B 비교
- [ ] 벤치마크 하네스 실측

### v3 (장기)
- [ ] FAANG(SSS) 영어 이력서 (스핀오프)
- [ ] 주피터 스타일 인라인 편집
- [ ] Claude Agent SDK 포팅
- [ ] 웹앱 버전 (BYOK 패턴)

전체 계획: [DEVELOPMENT_REPORT.md § 14](DEVELOPMENT_REPORT.md#14-향후-계획)

---

## 💡 설계 하이라이트

이 시스템은 **단순 모놀리식도, 급진적 분해도 아닌 하이브리드**입니다. 주요 의사결정:

1. **판단은 분리하지 않음** — Pre-commitment / Realist Check / 강점≤3 / ADVERSARIAL 규칙은 단일 Opus 리즈너 안에서만. 분해 시 품질 저하 위험.
2. **기계적 작업만 분리** — 허세어 카운트, PII 감지, 스택 추출 → Haiku로 비용 절감.
3. **한국어 linter denylist** — 기술 키워드(샤딩/배포 등)를 "순화" 하는 순간 스크리너 통과 신호 파괴. 50+ 용어 보호.
4. **Ralph 루프 bounded** — 주관적 콘텐츠에서 무제한 루프는 rubber-stamp/divergence. max 2 iter + graceful degradation.
5. **Critic 계약 검증만** — 주관적 재판정 금지. 20 rules 구조 체크만.

상세 근거: [DEVELOPMENT_REPORT.md § 부록 A.2](DEVELOPMENT_REPORT.md#a2-critical-의사결정-anti-pattern-방지)

---

## 📜 라이선스

MIT License — [LICENSE](LICENSE)

---

## 🙏 감사의 글

- [Anthropic](https://www.anthropic.com) · Claude 4.6 모델 + Claude Code CLI
- [Pandoc](https://pandoc.org) · Markdown → HTML 변환
- Blind 2026 tier 정보 기반 회사 분류
- 한국 IT 백엔드 커뮤니티의 이력서 검수 경험

---

**Made with Claude Code + 5 specialized agents** · 📧 Feedback welcome
