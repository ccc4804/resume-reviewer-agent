# viewer/

Pandoc HTML 렌더링 레이어 — 로컬 MVP용 뷰어 파일 모음.

## 파일 구성

| 파일 | 역할 |
|------|------|
| `style.css` | Pandoc 리포트용 커스텀 CSS 테마 (한글 폰트, 반응형, 다크모드) |
| `index-template.html` | 정적 인덱스 페이지 템플릿 |
| `gen-index.sh` | `reviews/` 디렉터리를 스캔해 `reviews/index.html` 재생성 |

---

## style.css 사용법

### Pandoc 리포트 생성 시

```bash
pandoc final-report.md \
  --standalone \
  --toc \
  --toc-depth=2 \
  --css=../../viewer/style.css \
  -o report.html
```

`--css` 경로는 `report.html` 기준 상대경로로 지정합니다.
`reviews/RUN_ID/report.html` 위치에서는 `../../viewer/style.css` 가 됩니다.

CSS를 HTML에 **인라인 포함**하려면 `--embed-resources --standalone` 옵션을 추가합니다
(단일 파일 배포, 오프라인 열람에 유용):

```bash
pandoc final-report.md \
  --standalone \
  --embed-resources \
  --toc \
  --css=../../viewer/style.css \
  -o report.html
```

### Pandoc 최소 요구 버전

Pandoc 2.11 이상 권장. `--embed-resources` 는 3.0 이상.

---

## gen-index.sh 사용법

`run.sh --list` 또는 각 리뷰 실행 완료 후 자동 호출됩니다.
직접 실행하려면:

```bash
# 프로젝트 루트에서
bash viewer/gen-index.sh
```

`reviews/index.html` 이 재생성됩니다. 브라우저로 열려면:

```bash
open reviews/index.html          # macOS
xdg-open reviews/index.html      # Linux
```

### 전제 조건

- `reviews/` 디렉터리가 존재해야 합니다.
- 각 실행 디렉터리(`reviews/YYYYMMDD_HHMMSS/`) 안에 `final-report.md` 가 있어야 합니다.
- `final-report.md` 첫 30줄에 아래 형식의 메타데이터가 포함되어야 합니다:

```markdown
- verdict: REJECT
- tier: 빅테크
- level: 시니어
- resume: kim_jungwoo_resume.pdf
```

---

## 커스터마이징 팁

### 폰트 교체

`style.css` 상단의 `font-family` 스택에서 원하는 폰트로 교체하세요.
Pretendard 웹폰트를 CDN으로 로드하려면 `<head>` 에 추가:

```html
<link rel="stylesheet"
  href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard/dist/web/static/pretendard.css" />
```

Pandoc `--include-in-header` 옵션으로 HTML 헤더에 주입할 수 있습니다:

```bash
pandoc final-report.md \
  --include-in-header=viewer/font-head.html \
  --css=../../viewer/style.css \
  -o report.html
```

### 섹션 색상 변경

`style.css` 의 `h2` 규칙에서 `color` 와 `border-left-color` 를 수정합니다:

```css
h2 {
  color: #7c3aed;           /* 보라색 계열로 변경 */
  border-left-color: #7c3aed;
}
```

### Severity 색상

`.critical`, `.major`, `.minor`, `.strength` 유틸리티 클래스로 강조 표시합니다.
Pandoc Markdown 에서 클래스 부여:

```markdown
::: {.critical}
**[CRITICAL]** 핵심 역량 기술 부재
:::
```

### VERDICT 박스 추가 선택자

`style.css` 의 `h2#verdict` 셀렉터 목록에 실제 사용하는 id 를 추가합니다:

```css
h2#verdict,
h2[id^="최종-판정"],
h2[id^="종합-의견"] {
  /* 기존 스타일 그대로 적용됨 */
}
```
