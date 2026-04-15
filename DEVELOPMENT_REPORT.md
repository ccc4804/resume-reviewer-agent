# Resume Reviewer Agent — 개발 프로세스 & 최종 명세

> 한국 IT 백엔드 이력서 검수 에이전트 시스템
> 작성일: 2026-04-15 · 문서 상태: 최종 · 공유용

---

## 목차

1. [프로젝트 개요](#1-프로젝트-개요)
2. [초기 요구사항 (v1 Origin)](#2-초기-요구사항-v1-origin)
3. [v2 고도화 요구사항](#3-v2-고도화-요구사항)
4. [아키텍처 설계](#4-아키텍처-설계)
5. [작업 단계 & 진행 이력](#5-작업-단계--진행-이력)
6. [기능 명세 (FR)](#6-기능-명세-fr)
7. [비기능 명세 (NFR)](#7-비기능-명세-nfr)
8. [가드레일 & 제약](#8-가드레일--제약)
9. [품질 관리: Ralph 루프 & 검수 프로세스](#9-품질-관리-ralph-루프--검수-프로세스)
10. [로컬 MVP 배포 레이어](#10-로컬-mvp-배포-레이어)
11. [사용 방법](#11-사용-방법)
12. [기술 스택 & 모델 선택](#12-기술-스택--모델-선택)
13. [파일 레이아웃](#13-파일-레이아웃)
14. [향후 계획](#14-향후-계획)
15. [변경 이력](#15-변경-이력)

---

## 1. 프로젝트 개요

**목적**: 한국 IT 기업 채용 시장에 특화된 백엔드 개발자 이력서 자동 검수 시스템

**핵심 가치**:
- 3초·30초·3분 채용 현장 시뮬레이션
- Blind 2026 Tier 기반 40+ 기업 매칭 점수
- 한국어 맥락/문맥/단어 선정 리뷰 (기술어 보호)
- Critic 계약 검증 루프 (bounded retry)
- 실시간 진행 표시 (agent 단계별)
- 로컬 실행 + 브라우저 결과 뷰어

**타겟 사용자**: 국내 IT 백엔드 개발자 (3~7년차 미드/주니어/시니어)

---

## 2. 초기 요구사항 (v1 Origin)

### 2.1 원 요구

- 한국 IT 채용 시장(네카라쿠배당토 + 쿠팡/당근/토스) 특화
- 3-role 합본: Architect(구조) + Critic(냉혹) + Analyst(누락)
- READ-ONLY: 이력서 직접 수정 금지
- 라인 번호 인용 + Before/After 예시 필수
- Google XYZ Formula + STAR-L 프레임워크

### 2.2 v1 산출물

| 파일 | 타겟 | 모델 |
|---|---|---|
| `resume-reviewer-kr-bigtech.md` | 1티어 (네카라쿠배당토) | Opus 4.6 |
| `resume-reviewer-kr-midtier.md` | 2티어 (중견/SI/스타트업) | Opus 4.6 |

### 2.3 v1의 한계

| 항목 | 문제 |
|---|---|
| 비용 | 모든 작업 Opus → 검수 1건당 약 $0.60 |
| 지연 | 순차 실행 약 90초 |
| 누락 기능 | 한국어 맥락/문맥/단어 선정 리뷰 없음 |
| 가시성 | 회사별 매칭이 합본 안에 묻힘 |
| 검수 루프 | 결과 품질 재검증 메커니즘 없음 |

---

## 3. v2 고도화 요구사항

### 3.1 원문 요구 (사용자)

> 이력서를 전달하면 IT 회사별 매칭 점수, 리뷰, 그리고 대한민국 이력서로써 한글로 작성된 이력서의 맥락, 문맥, 단어 선정 등을 검토하여 수정 포인트 알려줘. 기능별 에이전트들을 분리해줘. Claude 모델을 선정하여 token 소비를 최적화해줘. 팀으로 검토 및 실행. 리뷰어 에이전트가 통과시키지 않으면 반복.

### 3.2 요구사항 분해 (6개 핵심)

| ID | 요구 | 종류 | v1 상태 | v2 목표 |
|---|---|---|---|---|
| R1 | IT 회사별 매칭 점수 | 기능 | 합본 안 숨김 | 독립 섹션 + 근거 라인 |
| R2 | 이력서 리뷰 | 기능 | 6-phase | 품질 유지·향상 |
| R3 | **한국어 맥락/문맥/단어** | **기능 NEW** | **없음** | 전용 에이전트 + denylist |
| R4 | 기능별 에이전트 분리 | 비기능 | 모놀리식 | Hybrid (기계적 분리) |
| R5 | 모델 티어링 (토큰 최적화) | 비기능 | 전부 Opus | Haiku/Sonnet/Opus 혼합 |
| R6 | 팀 검토 + 미통과 반복 | 비기능 | 없음 | Coordinator + Critic + 재시도 |

### 3.3 추가 진화 요구 (반복 이터레이션 중 추가)

| ID | 요구 | 시기 |
|---|---|---|
| R7 | Blind 2026 40+ 기업 매칭 (SSS~F tier) | v2.1 |
| R8 | 주니어(0-2yr) 전용 rubric | v2.1 |
| R9 | JD 기반 매칭 (채용공고 분석) | v2.1 |
| R10 | 시니어(8+yr) 전용 rubric + IC-track carve-out | v2.1 |
| R11 | Java/Kotlin 동등 처리 (JVM 언어 차별 금지) | v2.1 |
| R12 | 진행 상태 실시간 표시 (stream-json) | v2.1.1 |
| R13 | 로컬 MVP 웹 뷰어 (Pandoc + 인터랙티브 JS) | v2.1 |
| R14 | 9-section 엄격 준수 (3-layer 방어) | v2.1 |
| R15 | UI/UX 가독성 개선 (main-layout 구조) | v2.1.x |

---

## 4. 아키텍처 설계

### 4.1 핵심 설계 원칙 (Critic 검토 반영)

1. **판단은 분리하지 않는다**: Pre-commitment / Realist Check / ADVERSARIAL / 강점≤3 / 면접질문 예측 / VERDICT 판정은 **단일 Opus 리즈너** 안에서만 수행. 이 교차 절단 불변식은 쪼갤 수 없음.
2. **기계적 작업만 분리**: 허세어 카운트, 이직 빈도, 레거시 PII, 스택 추출 → Haiku
3. **한국어 리뷰어는 advisory only**: 기술어 denylist (샤딩/배포/Kafka 등) 준수, 판단 에이전트 veto
4. **Critic 루프는 계약 검증만**: 주관적 재평가 금지, max 2 iter
5. **AST 압축 + 프롬프트 캐싱 필수**: 분해 비용 절감

### 4.2 에이전트 로스터 (7개)

| # | Agent | 책임 | 모델 | 위치 |
|---|---|---|---|---|
| 0 | `resume-reviewer-coordinator` | DAG 디스패치, tier/level 결정, retry 제어 | **sonnet-4.6** | Root |
| 1 | `resume-prescan-extractor` | 허세어/PII/연차/스택 추출 | **haiku-4.5** | Wave A |
| 2 | `korean-language-linter` | 맥락/문맥/단어 (denylist 가드) | **sonnet-4.6** | Wave A |
| 3 | `company-stack-mapper` | 회사 매핑 (alias 지원) | **haiku-4.5** | Wave A |
| 4 | `jd-analyzer` | JD 추출 (선택) | **haiku-4.5** | Wave A (opt) |
| 5 | `resume-reviewer-judge` | 통합 판단 엔진 (6-phase, 9-section 생성) | **opus-4.6** | Wave B |
| 6 | `critic-verifier` | 계약 검증 20 rules (mode-aware) | **opus-4.6** | Wave C |

### 4.3 실행 DAG

```
[user: resume_path, --full|--tier|--jd|--junior|--senior]
                       ↓
          ┌────────────────────────┐
          │ coordinator (sonnet)   │ ← tier/level 자동 감지
          └────────────┬───────────┘
                       │ Wave A 병렬 fan-out
       ┌───────────────┼───────────────┬──────────────┐
       ▼               ▼               ▼              ▼ (opt)
 ┌──────────┐  ┌──────────────┐  ┌────────────┐  ┌──────────┐
 │ prescan  │  │ ko-linter    │  │ mapper     │  │ jd-anal  │
 │ (haiku)  │  │ (sonnet)     │  │ (haiku)    │  │ (haiku)  │
 └────┬─────┘  └──────┬───────┘  └─────┬──────┘  └────┬─────┘
      └───────────────┴──────────┬─────┴──────────────┘
                                 ▼ barrier
                    ┌────────────────────────┐
                    │ judge (opus)           │ 6-phase + 9-section
                    │ ↳ bigtech/midtier/ranked rubric
                    │ ↳ junior/mid/senior level
                    └────────────┬───────────┘
                                 ▼
                    ┌────────────────────────┐
                    │ critic-verifier (opus) │ 20 rules contract check
                    └────────────┬───────────┘
                      pass       │      fail (max 2 retry)
                                 ▼
                         Final Report (9-section)
```

### 4.4 데이터 계약 (JSON Schema)

| 계약 | 생산자 | 소비자 | 주요 필드 |
|---|---|---|---|
| `prescan.schema.json` | prescan-extractor | judge, coordinator | stack_tokens, puffery_counts, tenure_stats, legacy_pii, years_experience, career_changer |
| `ko-lang.schema.json` | korean-language-linter | judge | findings (severity=MINOR only), denied_attempts, stats |
| `mapper.schema.json` | company-stack-mapper | judge | company_signals (matched/missing per company), open_questions |
| `jd.schema.json` | jd-analyzer | judge | required_must_have, required_nice_to_have, years_min, stack, domain |
| `final-report.schema.json` | judge | critic-verifier | 9 sections + verdict + predictions + findings + jd_match (opt) |

---

## 5. 작업 단계 & 진행 이력

### 5.1 Phase A — 기획 (Consensus 수립)

| 작업 | 담당 에이전트 | 산출물 |
|---|---|---|
| 요구사항 분해 | `analyst` | 20개 atomic function + ambiguity list |
| 아키텍처 설계 | `architect` | Agent 로스터 + DAG + 토큰 추산 |
| Adversarial 검토 | `critic` | 한국어 denylist 권고 / 모놀리식 유지 권고 |
| 합의안 작성 | 메인 쓰레드 | AGENTS_V2_PLAN.md |

**핵심 발견 (critic 권고)**:
- 모놀리식 판단을 분해하면 품질 저하 (Pre-commitment/Realist Check/ADVERSARIAL 규칙은 단일 리즈너 필요)
- 한국어 linter 없이 분해 시 기술 키워드 파괴 위험 (샤딩→분할)
- Ralph 루프 무제한 시 rubber-stamp 위험 → bounded 2 iter

### 5.2 Phase B — 구현 (병렬 executor)

| 작업 | 산출물 |
|---|---|
| Coordinator + Judge | `resume-reviewer-coordinator.md`, `resume-reviewer-judge.md` |
| Prescan + Mapper + JSON schemas | 5 파일 |
| Korean Linter + Denylist + Register Guide | 3 파일 |
| Critic + Rubrics + Docs | 5 파일 |

### 5.3 Phase C — 검수 (1차)

- **Critic 리뷰**: 3 CRITICAL + 6 MAJOR 발견
- **Verifier 수락기준 감사**: 8 AT 전부 PASS

### 5.4 Phase D — 수정 (iter 2)

| 수정 대상 | 수정 |
|---|---|
| 계약/스키마 정합성 | 8개 파일 수정 + `mapper.schema.json` 신규 |
| 코디네이터/Critic/Judge 로직 | 4개 파일 수정 |

### 5.5 Phase E — 재검수 (iter 2)

- **Critic**: 모든 이슈 RESOLVED, VERDICT: PASS
- **Architect Gate**: `mapper` schema mismatch 발견 → 즉시 수정 → APPROVED

### 5.6 Phase F — v2.1 확장

| 확장 | 산출물 |
|---|---|
| Blind 2026 Tier | `tier-ranking-2026.md` (22KB, 40+ 회사), `company-aliases.md` |
| Junior Rubric | `junior-rubric.md` (0-2yr) |
| JD Matching | `jd-analyzer.md`, `jd.schema.json` |
| Senior Rubric | `senior-rubric.md` (8yr+, IC-track carve-out) |
| Java/Kotlin 동등 | `language-equivalence.md` + 전 파일 가드 |

### 5.7 Phase G — 로컬 MVP 레이어

| 산출물 | 역할 |
|---|---|
| `scripts/review-resume.sh` | 쉘 래퍼 (claude -p 호출 + atomic rename + pandoc) |
| `scripts/prompt-template.md` | Claude Code 프롬프트 (640 bytes 경량) |
| `scripts/progress-monitor.py` | stream-json 파싱 + agent 단계별 표시 |
| `viewer/style.css` | Slate/Indigo 테마 (다크모드) |
| `viewer/viewer.js` | 인터랙션 (severity filter, collapsible, scrollspy, FAB) |
| `viewer/gen-index.sh` | reviews 이력 인덱스 |
| `install.sh` | 원클릭 설치 |

### 5.8 Phase H — UI/UX 반복 개선

| 이터레이션 | 문제 | 해결 |
|---|---|---|
| UX-1 | TOC 목차가 고정 겹침, 디자인 미흡 | Slate/Indigo 리디자인, 카드 섹션, pill 뱃지 |
| UX-2 | 9-section 스펙 드리프트 | prompt + judge + critic 3-layer 방어 |
| UX-3 | TOC 줄바꿈으로 링크 겹침 | Python post-process 정규화 |
| UX-4 | verdict hero가 header 내부 주입 | `</header>` 뒤로 이동 |
| UX-5 | TOC가 content h1 위로 overlap | grid-column 명시 + `body > h1` col 2 |
| UX-6 | Grid row 높이가 TOC에 맞춰 늘어남 → 빈 공간 | `main-layout` wrapper + `align-items: start` |
| UX-7 | 메타데이터 `Experience Level` 노출 | post-process에서 완전 제거 |

---

## 6. 기능 명세 (FR)

### FR-1. 회사별 매칭 점수 (R1)
- **입력**: 이력서 파일, tier 파라미터(bigtech|midtier|both|ranked|auto)
- **출력**: 각 타겟 회사/카테고리별 0-5점 + 근거 라인 번호 + 매칭/누락 신호
- **대상**:
  - bigtech (5 필수): 네이버·카카오·쿠팡·토스·당근 (라인·배민 선택)
  - midtier (7 카테고리): 커머스/O2O/SaaS·B2B/핀테크2/콘텐츠/SI/게임/물류
  - ranked (Blind 2026 40+): SSS(해외제외)·SS·S·AA·A·B·닷컴·C·D·E·F tier

### FR-2. 이력서 리뷰 (R2)
v1 6-phase 전면 보존:
- Pre-commitment Predictions (예측 적중률 트래킹)
- Structural Scan (구조/서사 + 한국 특화)
- Content Deep Dive (STAR-L + Google XYZ)
- Gap Analysis (없는 것 찾기)
- Multi-perspective Review (3단계 필터 + 회사 매칭)
- Realist Check + Self-Audit
- ADVERSARIAL 자동 승격 (CRITICAL ≥ 3)
- 강점 ≤ 3 honesty rule
- 자소서 hallucination 가드 (파일 부재 시 PASS/FAIL 금지)

### FR-3. 한국어 리뷰 (R3, NEW)
- **맥락(context)**: 주어/객체 모호성, 섹션 간 연결성
- **문맥(flow)**: 시제 일관성, 격식체/평어체 혼용, 연결어
- **단어 선정(word choice)**: 조사/어미 오류, 구어체→문어체
- **가드레일**: 기술 용어 denylist (50+ 용어) 수정 금지
- **권한**: Advisory only, judge veto
- **severity 상한**: MINOR만 허용

### FR-4. Critic Verifier 루프 (R6)
- **검증 범위**: 계약 준수만 (주관적 재평가 금지)
- **체크리스트**: 20 rules
- **재시도**: 초기 1회 + 재시도 1회 = 최대 2회
- **실패 시**: graceful degradation (리포트 + critic 지적 첨부)

### FR-5. 연차별 Routing (R8, R10)
| years_experience | level | rubric |
|---|---|---|
| 0-2 | junior | `junior-rubric.md` |
| 3-7 | mid | bigtech/midtier |
| 8+ | senior | `senior-rubric.md` (+IC carve-out) |
| null | unknown | mid 폴백 + Open Question |

**수동 override**: `--junior` / `--mid` / `--senior` / `--no-junior`

### FR-6. Java/Kotlin 동등 처리 (R11)
- Java ↔ Kotlin 상호 매칭 (JVM 언어)
- "Kotlin 선호" 회사에 Java 지원자도 감점 금지
- Coroutine/Virtual Thread 같은 고급 기능 갭은 별도 평가 가능

### FR-7. JD 매칭 모드 (R9)
- `--jd <path|text>` 제공 시 Wave A에 jd-analyzer 추가
- must_have/nice_to_have/years_gap/stack_gap 평가
- judge Phase 5-0 dedup (JD+tier 동일 토큰 중복 방지)

### FR-8. 진행 상태 표시 (R12)
- stream-json 모드로 agent 호출 실시간 캡처
- 각 단계: 🎯 Coordinator / 📋 Prescan / 🇰🇷 한국어 / 🏢 회사 매핑 / 📝 JD / ⚖️ Judge / ✅ Critic
- 이벤트 카운터 + 바이트 카운터 + stale warning (90s+)

### FR-9. 웹 뷰어 (R13)
- Pandoc 단일 HTML (embed-resources)
- 인터랙티브: severity filter pills + collapsible sections + P0 checklist + before/after badges + scrollspy TOC + back-to-top
- 다크모드 자동 감지
- 한국어 폰트 스택 (Pretendard, Noto Sans KR, Apple SD Gothic Neo)

---

## 7. 비기능 명세 (NFR)

| ID | 항목 | 목표 | 근거 |
|---|---|---|---|
| NFR-1 | 토큰 비용 | v1 대비 -20% 이상 (캐싱 포함) | R5 |
| NFR-2 | 벽시계 시간 | v1 대비 -50% (4-8분) | Wave A 병렬화 |
| NFR-3 | VERDICT 일관성 | v1 대비 ±1 severity 이내 | 품질 회귀 방지 |
| NFR-4 | 재현성 | 동일 입력 → 동일 VERDICT | 계약 기반 검증 |
| NFR-5 | 확장성 | rubric 파일 수정만으로 회사 추가 | 유지보수성 |
| NFR-6 | 로컬 처리 | PII 외부 서버 전송 없음 | 개보법 준수 |
| NFR-7 | 크로스 플랫폼 | macOS/Linux bash 3.2 호환 | 배포 범용성 |
| NFR-8 | 접근성 | WCAG AA contrast, keyboard nav, lang="ko" | UI 품질 |

---

## 8. 가드레일 & 제약

### 8.1 판단 분리 금지

다음은 단일 Opus 리즈너 안에서만 수행:
- Pre-commitment Predictions ↔ Phase 6 적중률 태깅
- Realist Check (4-question self-audit)
- ADVERSARIAL 승격 (CRITICAL ≥ 3)
- 강점 ≤ 3 honesty rule
- 면접 질문 예측
- 최종 VERDICT + P0/P1/P2 Action Plan

### 8.2 한국어 리뷰어 Denylist (50+ 용어 보호)

**절대 수정 금지** (기술 키워드 = 스크리너 필터 통과 신호):
- 배포, 릴리즈, 롤백, 마이그레이션, 블루그린, 카나리
- Kafka, MSA, JPA, Redis, Spring, Kotlin, Java
- 샤딩, 파티셔닝, 인덱스, N+1, 트랜잭션, 락
- 스케일아웃, 스케일업, 로드밸런싱, 서킷브레이커
- CORS, CSRF, JWT, OAuth, RBAC
- 단독, 주도, 완성, 풀스택 (**허세어 — judge 영역**)

### 8.3 Critic 20 Rules (계약 기반)

1. VERDICT 존재 + 4 values 중 하나
2. Pre-commitment Predictions + hit/miss 태그
3. 3단계 필터 (3s/30s/3min) 완비
4. 강점 ≤ 3 (4개 이상 FAIL)
5. 강점 <3일 시 "3번째 미발견" 명시
6. CRITICAL/MAJOR에 line_ref 존재
7. CRITICAL/MAJOR에 before/after 존재
8. CRITICAL/MAJOR에 interview_attack 존재
9. Gap Analysis 분량 ≥ Content Review × 50%
10. Action Plan P0/P1/P2 완비
11. 회사 매칭 커버리지 (mode-aware: junior/jd/bigtech/midtier/ranked)
12. 매칭 점수에 evidence_line
13. 한국어 리뷰 섹션 존재 + 2/3 카테고리 내용
14. linter 기술어 denylist 위반 0건
15. ADVERSARIAL 승격 시 THOROUGH 언급 금지
16. 자소서 파일 부재 시 PASS/FAIL 금지
17. linter severity MINOR만 허용
18. Rubric lazy-load (tier=ranked 명시 시만 full load)
19. VERDICT suffix 4 variants regex
20. 9-section 완전성 regex check

### 8.4 검수 루프 상한
- Critic 호출 **최대 2회** (무한 루프 방지)
- 2회 실패 시 graceful degradation

### 8.5 Hallucination 방지
- 자소서 파일 부재 시 PASS/FAIL 금지
- years_experience null 시 연차 기반 체크 skip → Open Question

---

## 9. 품질 관리: Ralph 루프 & 검수 프로세스

### 9.1 Ralph Loop (사용자 검수 반복 요구 R6)

**구조**:
```
실행 → 검수 → 원인 분석 → 수정 → 재검수
  ↑                                    │
  └────────── 승인 시까지 반복 ───────┘
             (bounded: 최대 2 iter)
```

**사용 조건**:
- 복잡 작업이 한 번에 완료되기 어려울 때
- 사용자 승인 기준 명시적 필요

### 9.2 검수 에이전트

| 에이전트 | 역할 | 호출 시점 |
|---|---|---|
| `analyst` | 요구사항 분해, 모호성 식별 | 기획 단계 |
| `architect` | 아키텍처 설계 + 최종 gate | 구현 전/후 |
| `critic` | Adversarial 검토 | 구현 후 즉시 |
| `verifier` | 계약/수락 기준 감사 | 배포 직전 |
| `designer` | UI/UX 리디자인 | UX 이슈 발생 시 |

### 9.3 실행 기록

| Phase | Iter | Critic | Architect | 결과 |
|---|---|---|---|---|
| v2 초기 | 1 | 3 CRITICAL + 6 MAJOR | - | REVISE |
| v2 초기 | 2 | PASS | APPROVED_WITH_FOLLOWUP (mapper schema) | APPROVED |
| v2.1 확장 | 1 | 3 CRITICAL + 3 MAJOR | - | REVISE |
| v2.1 확장 | 2 | PASS | APPROVED | APPROVED |
| Experience Level | 1 | REVISE (suffix drift, IC false positive) | APPROVED_WITH_FOLLOWUP | - |
| Experience Level | 2 | PASS | APPROVED | APPROVED |
| UI/UX v2 | 1 | 5 CRITICAL + 10 MAJOR | - | REVISE |
| UI/UX v2 | 2 | PASS | APPROVED | APPROVED |
| Layout fix | 1 | 5 CRITICAL | - | REVISE |
| Layout fix | 2 | PASS | - | APPROVED |

---

## 10. 로컬 MVP 배포 레이어

### 10.1 아키텍처

```
User Terminal
     │
     ▼
./scripts/review-resume.sh --full <resume.md>
     │
     ├─ 의존성 체크 (claude CLI, pandoc ≥2.19, python3)
     ├─ 에이전트 파일 체크 (~/.claude/agents/)
     ├─ run_id 생성 (timestamp + sha8)
     ├─ reviews/{run_id}/ 디렉토리
     ├─ 이력서 복사 → resume.md
     │
     ▼
claude -p "<prompt-template>" --dangerously-skip-permissions
           --output-format stream-json --verbose
     │ stdout (stream-json events)
     ▼
python3 progress-monitor.py
     ├─ stderr: 실시간 진행 표시 (spinner + agent stage + event count)
     └─ stdout: 최종 markdown 리포트
     │
     ▼
final-report.md.tmp → mv → final-report.md (atomic)
     │
     ▼
pandoc --standalone --embed-resources → report.html
     │
     ▼
Python post-process (heading/TOC cleanup, severity classes, table wrap,
                     line-ref chip, verdict-hero, main-layout wrap, ...)
     │
     ▼
open report.html (브라우저)
```

### 10.2 구성 요소

**Shell Layer**:
- `scripts/review-resume.sh` (실행 래퍼, 410줄)
- `scripts/prompt-template.md` (640 bytes, 경량화)
- `scripts/progress-monitor.py` (stream-json 파서, ~230줄)
- `install.sh` (원클릭 설치)
- `viewer/gen-index.sh` (리뷰 이력 인덱스)

**Viewer Layer**:
- `viewer/style.css` (Slate/Indigo 테마, ~720줄)
- `viewer/viewer.js` (인터랙션, ~520줄)
- `viewer/index-template.html`
- `viewer/README.md`

**Docs**:
- `README_LOCAL_MVP.md`
- `QUICKSTART.md`
- `v2/README.md`
- `v2/INSTALL_V2.md`

### 10.3 UI/UX 개선 이력 (UX-1 ~ UX-7)

| 버전 | 핵심 변경 |
|---|---|
| v0 | Pandoc 기본 + 간단 CSS |
| UX-1 | Slate/Indigo 팔레트, 카드 섹션, pill 뱃지 |
| UX-2 | Severity CSS 활성화 (post-process regex), VERDICT hero |
| UX-3 | TOC 줄바꿈 정규화, 9-section 강제 |
| UX-4 | verdict-hero header 외부 이동 |
| UX-5 | Grid column 명시 + `body > h1` col 2 |
| UX-6 | `.main-layout` wrapper + `align-items: start` |
| UX-7 | 메타데이터 완전 제거, `lang="ko"` 추가 |

---

## 11. 사용 방법

### 11.1 설치

```bash
tar -xzf resume-reviewer-agent-v2.tar.gz
cd resume-reviewer-agent-v2
./install.sh
```

`install.sh`가 수행:
- 의존성 확인 (`claude`, `pandoc ≥2.19`, `python3`)
- 7개 에이전트를 `~/.claude/agents/` 로 복사
- 스크립트 실행 권한 부여

### 11.2 기본 실행

```bash
# 모든 기능 활성화 (권장)
./scripts/review-resume.sh --full ~/Downloads/my-resume.md

# 특정 tier + level
./scripts/review-resume.sh ~/resume.md --tier bigtech --senior

# JD 매칭 포함
./scripts/review-resume.sh --full ~/resume.md --jd ~/jd.txt

# 옵션 순서 무관
./scripts/review-resume.sh --full ~/resume.md
./scripts/review-resume.sh ~/resume.md --full
```

### 11.3 옵션

| 옵션 | 기본값 | 설명 |
|---|---|---|
| `--full` | - | tier=ranked + 전체 기능 |
| `--tier <v>` | auto | bigtech\|midtier\|both\|ranked |
| `--junior` / `--mid` / `--senior` | auto | 연차 강제 |
| `--no-junior` | - | junior 자동 감지 억제 |
| `--jd <path>` | - | 채용 공고 파일 |
| `--no-open` | false | 브라우저 자동 열기 억제 |
| `--list` | - | 과거 리뷰 목록 |
| `--clean` | - | 과거 리뷰 삭제 |

### 11.4 결과 구조

```
reviews/20260415-113633-3b8d9757/
├── resume.md               # 원본 복사
├── final-report.md         # 9섹션 markdown (20KB)
├── report.html             # 단일 HTML (51KB, 인터랙티브)
├── viewer.js               # JS (19KB)
└── claude-stderr.log       # 에러 로그 (정상 0 bytes)
```

### 11.5 리포트 9 섹션

1. Verdict & Pre-commitment Predictions
2. 3단계 필터 시뮬레이션 (3초/30초/3분)
3. Findings (강점 ≤3 / CRITICAL / MAJOR / MINOR)
4. Gap & Trim
5. 표현·정량 감사 (허세어 + Google XYZ)
6. STAR-L Matrix
7. 회사 매칭 (tier=ranked 시 Blind 2026 40+)
8. Open Questions + P0/P1/P2 Action Plan
9. 한국어 서술 검토

---

## 12. 기술 스택 & 모델 선택

### 12.1 Claude 모델 티어링 전략

| 모델 | 사용처 | 이유 |
|---|---|---|
| **Opus 4.6** | judge (6-phase 판단), critic (계약 검증) | 복잡 추론 + 강력한 편향 제어 |
| **Sonnet 4.6** | coordinator (DAG 디스패치), korean-language-linter (미묘한 언어 판단) | 균형형, 빠른 응답 |
| **Haiku 4.5** | prescan-extractor, company-stack-mapper, jd-analyzer | 기계적 추출 (정규식 수준) |

### 12.2 비용 추산

| 모드 | 평균 비용 | 비교 |
|---|---|---|
| v1 모놀리식 Opus | ~$0.60 | baseline |
| v2 기본 (tier=auto) | ~$0.40 | -33% |
| v2 `--full` (tier=ranked) | ~$0.45 | -25% |
| v2 `--full --jd` | ~$0.50 | -17% |

**비용 분해** (예시 --full):
- Opus (judge + critic): 70%
- Sonnet (coordinator + linter): 20%
- Haiku (prescan + mapper + jd): 10%

### 12.3 실행 시간

| 모드 | 평균 |
|---|---|
| v1 순차 Opus | 약 90초 |
| v2 기본 | 2-4분 |
| v2 `--full` | 4-8분 |

---

## 13. 파일 레이아웃

```
resume-reviewer-agent-v2/
├── install.sh                          # 원클릭 설치
├── QUICKSTART.md                       # 3분 설치 가이드
├── README_LOCAL_MVP.md                 # 상세 사용 문서
├── DEVELOPMENT_REPORT.md               # 이 문서
├── .gitignore
├── scripts/
│   ├── review-resume.sh                # 메인 실행 (410줄)
│   ├── prompt-template.md              # Claude 프롬프트 (640B)
│   └── progress-monitor.py             # 진행 표시 (230줄)
├── viewer/
│   ├── style.css                       # 테마 (720줄)
│   ├── viewer.js                       # 인터랙션 (520줄)
│   ├── gen-index.sh                    # 인덱스 생성
│   ├── index-template.html
│   └── README.md
└── v2/
    ├── README.md                       # 아키텍처 개요
    ├── INSTALL_V2.md                   # 수동 설치 가이드
    ├── coordinator/
    │   └── resume-reviewer-coordinator.md
    ├── agents/
    │   ├── resume-reviewer-judge.md    # Opus 통합 판단
    │   ├── resume-prescan-extractor.md # Haiku 기계 추출
    │   ├── korean-language-linter.md   # Sonnet 언어 검토
    │   ├── company-stack-mapper.md     # Haiku 매핑
    │   ├── jd-analyzer.md              # Haiku JD 분석
    │   └── critic-verifier.md          # Opus 계약 검증
    ├── rubrics/
    │   ├── bigtech-rubric.md           # 1티어 5사
    │   ├── midtier-rubric.md           # 2티어 7 카테고리
    │   ├── junior-rubric.md            # 0-2yr
    │   ├── senior-rubric.md            # 8yr+ (IC carve-out)
    │   ├── tier-ranking-2026.md        # Blind 2026 40+
    │   ├── company-aliases.md          # 계열사 분리
    │   ├── language-equivalence.md     # Java/Kotlin 동등
    │   ├── tech-term-denylist.md       # 50+ 기술어 보호
    │   └── korean-register-guide.md    # 격식체/평어체
    └── contracts/
        ├── prescan.schema.json
        ├── ko-lang.schema.json
        ├── mapper.schema.json
        ├── jd.schema.json
        └── final-report.schema.json
```

---

## 14. 향후 계획

### v2.2 (단기)
- [ ] PDF/HWP/DOCX 입력 지원 (현재 markdown 전용)
- [ ] 사용자 지정 회사 목록 (runtime rubric override)
- [ ] 포트폴리오 GitHub README auto-fetch

### v2.3 (중기)
- [ ] 프론트엔드/풀스택 이력서 전용 rubric 분리
- [ ] 연봉 밴드 overlay (tier-ranking 연동)
- [ ] 다중 이력서 A/B 비교
- [ ] 벤치마크 하네스 실측 (AT-1, AT-2 런타임 검증)

### v3 (장기)
- [ ] FAANG(SSS) 영어 이력서 지원 (스핀오프)
- [ ] 주피터 스타일 인라인 편집 (검수 결과 옆에서 직접 수정)
- [ ] Agent SDK 포팅 (Claude Code CLI 탈피)
- [ ] 웹앱 버전 (BYOK 패턴, Clipboard API 안전 핸들링)

---

## 15. 변경 이력

| 버전 | 일자 | 주요 변경 |
|---|---|---|
| v1.0 | ~2025 | v1 에이전트 2종 (bigtech/midtier) |
| v1.1 | ~2025 | critic 검증 반영, 16섹션→8섹션 병합 |
| v2.0 | 2026-04-14 | Hybrid 분해, 한국어 리뷰 신규, critic 루프 |
| v2.1.0 | 2026-04-14 | Blind 2026 tier, junior/senior rubric, JD mode |
| v2.1.1 | 2026-04-14 | 진행 모니터 (progress-monitor.py) |
| v2.1.2 | 2026-04-14 | 로컬 MVP (shell + pandoc + interactive viewer) |
| v2.1.3 | 2026-04-14 | Java/Kotlin 동등 처리 |
| v2.1.4 | 2026-04-15 | UI/UX 리디자인 (Slate/Indigo, 카드, 뱃지) |
| v2.1.5 | 2026-04-15 | 9-section 스펙 강제 (3-layer 방어) |
| v2.1.6 | 2026-04-15 | 진행 표시 강화 (이벤트/바이트 카운터) |
| v2.1.7 | 2026-04-15 | 레이아웃 main-layout 재구성, 메타데이터 제거 |

---

## 부록: 개발 방법론 요약

### A.1 사용된 에이전트 패턴

- **Ralph Loop**: bounded 재시도 + reviewer 승인 게이트
- **Ultrawork**: 병렬 executor 파견
- **Architect Gate**: 최종 승인 필수
- **3-agent Consensus**: analyst + architect + critic

### A.2 Critical 의사결정 (Anti-pattern 방지)

1. **Naive 분해 거부**: Critic이 모놀리식 유지 권고 → 판단 에이전트 1개만 남기고 기계적 작업만 분리
2. **한국어 Linter Denylist**: 기술 키워드 보호 없이 분해 시 스크리너 통과 신호 파괴 위험
3. **Ralph Loop Bounded**: 주관적 콘텐츠에서 무제한 루프는 rubber-stamp/divergence 야기 → max 2 iter
4. **계약 기반 Critic**: 계약 검증만 수행, 주관적 재판정 금지

### A.3 품질 게이트

```
요구사항
  │
  ▼
[Analyst] 분해 + 모호성 식별
  │
  ▼
[Architect] 설계 + 토큰 추산
  │
  ▼
[Critic] Adversarial 검토 (구현 전)
  │
  ▼
[Executor] 병렬 구현
  │
  ▼
[Critic] 구현 검토 (iter 1)
  │
  ▼ (REVISE 시)
[Executor] 수정
  │
  ▼
[Critic] 재검토 (iter 2)
  │
  ▼ (PASS 시)
[Verifier] 수락 기준 감사
  │
  ▼
[Architect] 최종 게이트 → APPROVED
```

---

**문서 상태**: 최종 · 공유 가능
**작성자**: Multi-agent team (analyst + architect + critic + executor + designer + verifier)
**최종 업데이트**: 2026-04-15
