# Resume Reviewer v2 — 아키텍처 개요

> 한국 IT 백엔드 이력서 검수 시스템 (Claude Code 멀티 에이전트 파이프라인)

---

## v2.1 주요 기능

| 기능 | 설명 |
|------|------|
| 9-section 리포트 | VERDICT/예측/3단계필터/Findings/Gap/표현감사/STAR-L/회사매칭/ActionPlan/한국어검토 |
| Blind 2026 ranked | 40+ 회사 tier 매칭 (SS~F 11 tier) |
| 연차별 rubric | junior (0-2yr) / mid (3-7yr) / senior (8yr+) 자동 라우팅 |
| JD 매칭 | 채용 공고 기반 gap 분석 (`--jd`) |
| 한국어 검토 | 맥락/문맥/단어 선정 + 기술어 denylist 보호 |
| Critic 루프 | 20 rules 계약 검증 + bounded retry (max 2) |
| 실시간 진행 | progress-monitor.py 로 agent 단계별 표시 |

---

## 에이전트 로스터 (7)

| Agent | 모델 | 역할 | Wave |
|---|---|---|---|
| resume-reviewer-coordinator | Sonnet-4.6 | DAG 디스패치, tier/level 결정 | Root |
| resume-prescan-extractor | Haiku-4.5 | 허세어/PII/연차/스택 추출 | A (parallel) |
| korean-language-linter | Sonnet-4.6 | 맥락/문맥/단어 선정 (denylist 가드) | A (parallel) |
| company-stack-mapper | Haiku-4.5 | 회사 매핑 (alias 지원) | A (parallel) |
| jd-analyzer | Haiku-4.5 | JD 추출 (must_have/nice_to_have) | A (opt, --jd 시) |
| resume-reviewer-judge | Opus-4.6 | 6-phase 통합 판단, 9섹션 리포트 | B (sequential) |
| critic-verifier | Opus-4.6 | 20 rules 계약 검증 | C (max 2 retry) |

---

## 실행 DAG

```
user → coordinator (tier/level 결정)
         ├→ Wave A 병렬:
         │    prescan + ko-lang + mapper [+ jd-analyzer if --jd]
         ├→ Wave B: judge (Opus, 9섹션)
         └→ Wave C: critic (20 rules, max 2 retry)
```

판단 교차 절단 불변식 (Pre-commitment Predictions, Realist Check, ADVERSARIAL 승격, 강점 ≤3, VERDICT)은 단일 Opus judge가 수행합니다. 이 불변식은 분리할 수 없습니다.

---

## Rubric (8)

| 파일 | 적용 조건 | 담당 범위 |
|------|----------|----------|
| `bigtech-rubric.md` | tier=bigtech, mid (3-7yr) | 네카라쿠배토 5사, 기술 깊이/규모 기준 |
| `midtier-rubric.md` | tier=midtier, mid (3-7yr) | 7 카테고리 (커머스/핀테크/SaaS 등) |
| `junior-rubric.md` | level=junior (0-2yr), 자동 감지 | 성장 가능성/학습 속도/기여도 중심 |
| `senior-rubric.md` | level=senior (8yr+), 자동 감지 | IC carve-out, 조직 영향력/시스템 설계 |
| `tier-ranking-2026.md` | tier=ranked 또는 --full | Blind 2026 40+ 회사, SS~F 11 tier |
| `company-aliases.md` | company-stack-mapper 참조 | 토스/카카오/네이버/현대/LG/CJ 계열 분리 |
| `tech-term-denylist.md` | korean-language-linter 참조 | 50+ 기술어 보호 (Kafka/샤딩/MSA 등) |
| `korean-register-guide.md` | korean-language-linter 참조 | 격식체/평어체/조사/어미 |

---

## Contract (5)

| 파일 | 생성 Agent | 주요 추가 필드 |
|------|-----------|--------------|
| `prescan.schema.json` | resume-prescan-extractor | `career_changer`, `total_career_years` |
| `ko-lang.schema.json` | korean-language-linter | `severity=MINOR` only (기술어 제외) |
| `mapper.schema.json` | company-stack-mapper | `tier=ranked` enum, `open_questions` required |
| `jd.schema.json` | jd-analyzer | `must_have`, `nice_to_have`, `company_slug` |
| `final-report.schema.json` | resume-reviewer-judge | `jd_match` object, `predictions` hit tri-state |

---

## 파일 레이아웃

```
v2/
├── README.md                              # 이 문서
├── INSTALL_V2.md                          # 설치 & 사용 가이드
├── coordinator/
│   └── resume-reviewer-coordinator.md    # Sonnet-4.6
├── agents/
│   ├── resume-prescan-extractor.md       # Haiku-4.5
│   ├── korean-language-linter.md         # Sonnet-4.6
│   ├── company-stack-mapper.md           # Haiku-4.5
│   ├── jd-analyzer.md                    # Haiku-4.5 (NEW)
│   ├── resume-reviewer-judge.md          # Opus-4.6
│   └── critic-verifier.md                # Opus-4.6
├── rubrics/
│   ├── bigtech-rubric.md
│   ├── midtier-rubric.md
│   ├── junior-rubric.md                  # NEW
│   ├── senior-rubric.md                  # NEW
│   ├── tier-ranking-2026.md              # NEW
│   ├── company-aliases.md                # NEW
│   ├── tech-term-denylist.md
│   └── korean-register-guide.md
└── contracts/
    ├── prescan.schema.json
    ├── ko-lang.schema.json
    ├── mapper.schema.json
    ├── jd.schema.json                     # NEW
    └── final-report.schema.json
```

---

## 호출 진입점

사용자는 shell 래퍼만 호출하면 됩니다:

```bash
./scripts/review-resume.sh --full <resume_path>
./scripts/review-resume.sh --full <resume_path> --jd <jd_path>
```

자세한 사용법은 [INSTALL_V2.md](./INSTALL_V2.md) 또는 [../README_LOCAL_MVP.md](../README_LOCAL_MVP.md) 참고.

---

## 설계 원칙

1. **판단 모놀리식 유지**: Pre-commitment → Realist Check → ADVERSARIAL → VERDICT는 단일 Opus judge가 수행. 교차 절단 불변식은 분리하면 품질이 저하됩니다.
2. **한국어 리뷰어 denylist**: `korean-language-linter`는 기술 용어(Kafka/샤딩/MSA 등)를 절대 수정하지 않습니다. 격식체/조사/어미/존칭 일관성만 다룹니다.
3. **루프 bounded**: critic-verifier는 최대 2회만 실행됩니다. 2회 후에도 실패하면 graceful degradation(리포트 + critic 지적 appendix)으로 종료합니다.
4. **계약 검증만**: critic-verifier는 구조적 체크리스트만 실행합니다. judge의 severity 판단, 회사 매칭 적절성에 의견을 내지 않습니다.
5. **모드 인식 Rule 11**: critic Rule 11은 level(junior/senior) 및 tier(bigtech/midtier/ranked)에 따라 검증 기준이 다르게 적용됩니다.

---

## 변경 이력

| 버전 | 내용 |
|------|------|
| v2.0 | 6-agent hybrid 아키텍처 (coordinator + 5 helpers), 2개 rubric, 3개 contract |
| v2.1 | Blind 2026 tier-ranking, junior/senior rubric, JD mode (jd-analyzer), 20 rules critic, --full/--junior/--senior/--mid/--no-junior 플래그, company-aliases |
| v2.1.1 | 진행 모니터 (progress-monitor.py), 실시간 agent 단계별 표시 |
