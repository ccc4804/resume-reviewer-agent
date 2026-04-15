# Resume Reviewer — 로컬 MVP 실행 가이드

## 개요

Korean IT 이력서 리뷰를 **로컬에서 실행**하고, 결과를 **브라우저에서 HTML로 확인**하는 MVP 셸 레이어입니다.

- 모든 처리는 사용자 로컬 머신에서 Claude Code CLI가 수행합니다.
- 외부 서버로 데이터를 전송하지 않습니다.
- v2 멀티 에이전트 파이프라인(Coordinator → Wave A → Judge → Critic)을 그대로 사용합니다.
- 결과는 Pandoc으로 단일 이식성 HTML 파일로 변환됩니다.

---

## 요구사항

| 항목 | 설명 |
|------|------|
| Claude Code CLI | 최신 버전 설치 필요 |
| Anthropic API 접근 | 사용자 본인의 Claude 구독 또는 API 키 |
| Pandoc | HTML 리포트 생성에 사용 |
| v2 에이전트 | `~/.claude/agents/`에 설치되어 있어야 함 |

---

## 설치

### 1. Claude Code CLI

```
https://claude.ai/claude-code
```

설치 후 확인:

```bash
claude --version
```

### 2. Pandoc

```bash
# macOS
brew install pandoc

# Ubuntu / Debian
sudo apt install pandoc

# Windows (Chocolatey)
choco install pandoc
```

설치 후 확인:

```bash
pandoc --version
```

### 3. v2 에이전트 설치

`v2/agents/*.md` 및 `v2/coordinator/*.md` 파일을 `~/.claude/agents/`로 복사합니다.

```bash
cp v2/agents/*.md ~/.claude/agents/
cp v2/coordinator/*.md ~/.claude/agents/
```

상세 설치 절차는 [v2/INSTALL_V2.md](v2/INSTALL_V2.md)를 참고하세요.

### 4. 실행 권한 부여

```bash
chmod +x scripts/review-resume.sh
```

---

## 사용법

### 🎯 모든 기능 통합 실행 (권장)

```bash
./scripts/review-resume.sh my-resume.md --full
./scripts/review-resume.sh my-resume.md --full --jd ~/jd.txt
```

`--full` 플래그는 아래를 모두 활성화합니다:
- tier=ranked (Blind 2026 전체 40+ 회사 매칭)
- Experience level 자동 감지 (junior/mid/senior)
- 한국어 맥락·문맥·단어 검토
- 9섹션 통합 리포트
- JD 제공 시 JD 기반 gap 분석 추가

**예상 토큰 비용**: 일반 실행 대비 ~2배 (ranked = 더 많은 회사 매칭)

### 기본 실행 (tier 자동 감지, level 자동)

```bash
./scripts/review-resume.sh ~/Downloads/my-resume.md
```

### tier 명시

```bash
./scripts/review-resume.sh my-resume.md --tier bigtech
./scripts/review-resume.sh my-resume.md --tier midtier
./scripts/review-resume.sh my-resume.md --tier both
```

### 경력 레벨 지정

```bash
./scripts/review-resume.sh my-resume.md --senior
./scripts/review-resume.sh my-resume.md --tier bigtech --senior
```

### JD(채용 공고) 포함 검수

```bash
./scripts/review-resume.sh my-resume.md --jd ~/Downloads/jd.txt
```

### 브라우저 자동 열기 비활성화

```bash
./scripts/review-resume.sh my-resume.md --no-open
```

---

## 출력 위치

각 실행마다 고유한 디렉토리가 생성됩니다:

```
reviews/
└── 20260414-153022-a1b2c3d4/
    ├── resume.md          # 원본 이력서 복사본
    ├── final-report.md    # 마크다운 검수 결과 (9섹션)
    └── report.html        # 브라우저용 단일 HTML 파일
```

`report.html`은 CSS와 콘텐츠가 임베드된 완전한 독립 파일입니다. 네트워크 없이 오프라인에서도 열 수 있습니다.

---

## 옵션 전체 목록

| 옵션 | 기본값 | 설명 |
|------|--------|------|
| `<resume_path>` | (필수) | 이력서 파일 경로 (`.md` 권장) |
| `--full` | — | 전체 기능 활성화 (tier=ranked + 모든 리뷰 차원 통합) |
| `--tier bigtech\|midtier\|both\|ranked\|auto` | `auto` | 평가 대상 기업 티어 |
| `--junior` | — | 신입/주니어 기준 적용 |
| `--mid` | — | 미드레벨 기준 적용 |
| `--senior` | — | 시니어 기준 적용 |
| `--no-junior` | — | 주니어 특화 체크 비활성화 |
| `--jd <경로 또는 텍스트>` | `none` | 채용 공고 파일 또는 텍스트 |
| `--no-open` | false | 완료 후 브라우저 자동 열기 비활성화 |
| `--list` | — | 과거 검수 결과 목록 출력 |
| `--clean` | — | 과거 검수 결과 삭제 (확인 프롬프트 포함) |

---

## 다중 실행 관리

### 과거 검수 목록 보기

```bash
./scripts/review-resume.sh --list
```

### 과거 검수 결과 정리

```bash
./scripts/review-resume.sh --clean
```

`--clean`은 삭제 전 확인을 요청합니다.

---

## 진행 상황 표시

`--full` 실행 시 Claude가 처리하는 동안 실시간으로 현재 에이전트 단계와 경과 시간이 터미널에 표시됩니다.

### 표시 예시

```
🚀 이력서 검수 시작
→ 🎯 Coordinator 시작
→ 📋 Prescan 시작
→ 🇰🇷 한국어 검토 시작
→ 🏢 회사 매핑 시작
✓ 📋 Prescan 완료 (38s)
✓ 🇰🇷 한국어 검토 완료 (45s)
✓ 🏢 회사 매핑 완료 (52s)
→ ⚖️  Judge (Opus) 시작
⠹ [02:15] ⚖️  Judge (Opus) 실행 중
✓ ⚖️  Judge (Opus) 완료 (97s)
→ ✅ Critic 시작
✓ ✅ Critic 완료 (61s)

🎉 완료 (4분 12초, 6개 agent 실행)
   • 📋 Prescan: 38s
   • 🇰🇷 한국어 검토: 45s
   • 🏢 회사 매핑: 52s
   • ⚖️  Judge (Opus): 97s
   • ✅ Critic: 61s
```

### 동작 방식

- `claude --output-format stream-json` 이벤트를 실시간으로 파싱하여 에이전트 단계를 표시합니다.
- 스피너(`⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏`)가 100ms마다 갱신되어 프로세스가 살아있음을 확인할 수 있습니다.
- 진행 상황 표시는 **stderr**로 출력되고, 검수 결과 본문은 **stdout**으로 분리됩니다.

### 폴백 모드

설치된 `claude` 버전이 `stream-json` 출력 형식을 지원하지 않는 경우, 자동으로 기본 텍스트 모드로 전환됩니다. 이 경우 간단한 스피너와 경과 시간, 출력 바이트 수만 표시됩니다.

```
⏳ 실행 중 (stream-json 미지원, 기본 모드)... 2-5분 예상됩니다.
⠹ [02:15] claude 실행 중... (12480 bytes)
```

### 총 예상 시간

| 실행 모드 | 예상 시간 |
|-----------|-----------|
| `--full` (ranked 티어, 전체 에이전트) | 2-5분 |
| 기본 실행 (auto 티어) | 1-3분 |

---

## 문제 해결

### `claude` 명령어를 찾을 수 없음

```
ERROR: 'claude' CLI not found on PATH.
```

Claude Code CLI가 설치되어 있지 않거나 PATH에 없습니다. [https://claude.ai/claude-code](https://claude.ai/claude-code)에서 설치하세요.

### `pandoc` 명령어를 찾을 수 없음

```
ERROR: 'pandoc' not found on PATH.
```

Pandoc을 설치하세요 (위 설치 섹션 참고).

### HTML에서 한글이 깨짐

시스템에 한글 폰트가 없는 경우 발생할 수 있습니다.

- macOS: 기본적으로 한글 폰트 포함 (별도 설치 불필요)
- Ubuntu: `sudo apt install fonts-noto-cjk`
- Windows: 맑은 고딕 등 시스템 한글 폰트 확인

### API 비용

v2 파이프라인은 에이전트별로 다른 모델을 사용합니다:

| 에이전트 | 모델 | 비용 비중 |
|---------|------|----------|
| `resume-reviewer-judge`, `critic-verifier` | Opus 4.6 | 높음 |
| `resume-reviewer-coordinator`, `korean-language-linter` | Sonnet 4.6 | 중간 |
| `resume-prescan-extractor`, `company-stack-mapper` | Haiku 4.5 | 낮음 |

이력서 1건 검수 기준 약 $0.15~0.40 (이력서 길이 및 retry 횟수에 따라 변동).

### 에이전트가 인식되지 않음

`~/.claude/agents/`에 에이전트 파일이 복사되어 있는지 확인하세요:

```bash
ls ~/.claude/agents/ | grep resume
```

---

## 보안 / 개인정보

- 모든 데이터(이력서, 검수 결과)는 **로컬 디렉토리에만 저장**됩니다.
- `reviews/` 디렉토리는 외부로 업로드되지 않습니다.
- Claude Code CLI는 Anthropic API를 통해 모델을 호출합니다. 이력서 내용이 API 요청에 포함됩니다. Anthropic의 데이터 처리 정책을 확인하세요.
- `reviews/` 디렉토리는 `.gitignore`에 추가하여 Git에 포함되지 않도록 권장합니다.

```bash
echo "reviews/" >> .gitignore
```

---

## 향후 계획

| 버전 | 기능 |
|------|------|
| v1.1 | 인터랙티브 line-ref 네비게이션 — HTML 리포트에서 지적 라인을 클릭하면 원본 이력서의 해당 위치로 이동 |
| v2.0 | 주피터 스타일 인라인 편집 — 검수 결과 옆에서 직접 이력서를 수정하고 즉시 재검수 실행 |
