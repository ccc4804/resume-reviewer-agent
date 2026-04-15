#!/usr/bin/env bash
# gen-index.sh — reviews/index.html 재생성
# 사용법: bash viewer/gen-index.sh [reviews_dir]
# run.sh의 --list 옵션 또는 각 실행 완료 후 자동 호출
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Accept optional reviews_dir argument (for invocation from review-resume.sh)
if [[ -n "${1:-}" ]]; then
  REVIEWS_DIR="$(cd "$1" 2>/dev/null && pwd)" || { echo "reviews/ 디렉터리가 없습니다: $1" >&2; exit 1; }
else
  REVIEWS_DIR="$(cd "${SCRIPT_DIR}/../reviews" 2>/dev/null && pwd)" || { echo "reviews/ 디렉터리가 없습니다" >&2; exit 1; }
fi

OUT_FILE="${REVIEWS_DIR}/index.html"

# ── 메타데이터 추출 함수 ──────────────────────────────────────────────────
extract_meta() {
  local report="$1"
  local key="$2"
  # 상위 30줄에서 key: value 패턴 파싱 (대소문자 무시)
  head -30 "$report" 2>/dev/null \
    | grep -i "^[[:space:]]*${key}[[:space:]]*:" \
    | head -1 \
    | sed 's/^[^:]*:[[:space:]]*//' \
    | sed 's/[[:space:]]*$//'
}

# ── VERDICT 단축어 → 배지 클래스 매핑 ───────────────────────────────────
verdict_class() {
  local v="$1"
  # bash 3.2 compatible uppercase via tr (no ${v^^})
  local vu
  vu="$(printf '%s' "$v" | tr '[:lower:]' '[:upper:]')"
  case "$vu" in
    REJECT*|REJ*)   printf 'REJ' ;;
    REVISE*|REV*)   printf 'REV' ;;
    ACCEPT*|ACC*)   printf 'ACC' ;;
    PASS*)          printf 'PASS' ;;
    FAIL*)          printf 'FAIL' ;;
    *)              printf 'UNK' ;;
  esac
}

verdict_label() {
  local v="$1"
  local vu
  vu="$(printf '%s' "$v" | tr '[:lower:]' '[:upper:]')"
  case "$vu" in
    REJECT*|REJ*)   printf 'REJECT' ;;
    REVISE*|REV*)   printf 'REVISE' ;;
    ACCEPT*|ACC*)   printf 'ACCEPT' ;;
    PASS*)          printf 'PASS' ;;
    FAIL*)          printf 'FAIL' ;;
    *)              printf '%s' "${v:-UNKNOWN}" ;;
  esac
}

# ── run_id → 사람이 읽기 좋은 시각 ──────────────────────────────────────
format_time() {
  local run_id="$1"
  # run_id 형식: YYYYMMDD_HHMMSS 또는 YYYYMMDD-HHMMSS
  local ts="${run_id//-/_}"
  local date_part="${ts%%_*}"
  local time_part="${ts##*_}"
  if [[ "${#date_part}" -eq 8 && "${#time_part}" -eq 6 ]]; then
    printf "%s-%s-%s %s:%s:%s" \
      "${date_part:0:4}" "${date_part:4:2}" "${date_part:6:2}" \
      "${time_part:0:2}" "${time_part:2:2}" "${time_part:4:2}"
  else
    printf '%s' "$run_id"
  fi
}

# ── 리포트 목록 수집 (mtime 내림차순) — 공백 안전, bash 3.2 compatible ────
SORTED_LIST="$(mktemp)"
while IFS= read -r -d '' f; do
  mt=$(stat -f "%m" "$f" 2>/dev/null || stat -c "%Y" "$f" 2>/dev/null || echo 0)
  printf '%s %s\n' "$mt" "$f"
done < <(find "$REVIEWS_DIR" -mindepth 2 -maxdepth 2 -name "final-report.md" \
  -not -path "*/\.*" -print0) \
  | sort -rn | cut -d' ' -f2- > "$SORTED_LIST"

REPORTS=()
while IFS= read -r line; do
  [[ -n "$line" ]] && REPORTS+=("$line")
done < "$SORTED_LIST"
rm -f "$SORTED_LIST"

# ── 실패한 (final-report.md 없는) run 디렉터리 수집 ──────────────────────
CRASHED_DIRS=()
while IFS= read -r -d '' d; do
  run_d="$(dirname "$d")"
  if [[ ! -f "${run_d}/final-report.md" ]]; then
    CRASHED_DIRS+=("$run_d")
  fi
done < <(find "$REVIEWS_DIR" -mindepth 2 -maxdepth 2 -name "claude-stderr.log" \
  -not -path "*/\.*" -print0)

GEN_TIME="$(date '+%Y-%m-%d %H:%M:%S')"

# ── HTML 생성 ─────────────────────────────────────────────────────────────
{
cat <<'HTML_HEAD'
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>이력서 검수 결과 — 로컬 실행 결과</title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: 'Pretendard', 'Noto Sans KR', 'Apple SD Gothic Neo',
                   'Malgun Gothic', -apple-system, BlinkMacSystemFont,
                   'Segoe UI', sans-serif;
      font-size: 15px; line-height: 1.7; color: #1a1a1a;
      background: #f8fafc; word-break: keep-all;
    }
    .page-wrap { max-width: 960px; margin: 0 auto; padding: 48px 24px 100px; }
    header { margin-bottom: 40px; border-bottom: 2px solid #e5e7eb; padding-bottom: 24px; }
    header h1 { font-size: 26px; font-weight: 700; color: #111827; margin-bottom: 6px; }
    header p { font-size: 14px; color: #6b7280; }
    .empty-state { background: #fff; border: 1px dashed #d1d5db; border-radius: 8px;
      padding: 48px 32px; text-align: center; color: #6b7280; }
    .empty-state h2 { font-size: 18px; font-weight: 600; color: #374151; margin-bottom: 12px; }
    .empty-state p { font-size: 14px; margin-bottom: 20px; }
    .empty-state pre { display: inline-block; background: #1e293b; color: #e2e8f0;
      padding: 14px 20px; border-radius: 6px;
      font-family: 'D2Coding','Fira Code','Consolas',monospace; font-size: 13px; text-align: left; }
    .runs-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 16px; }
    .runs-header h2 { font-size: 16px; font-weight: 700; color: #374151; }
    .runs-header .count { font-size: 13px; color: #6b7280; }
    .cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(420px,1fr)); gap: 16px; }
    .card { background: #fff; border: 1px solid #e5e7eb; border-radius: 8px; padding: 20px 22px;
      text-decoration: none; color: inherit; transition: box-shadow .15s, border-color .15s; display: block; }
    .card:hover { border-color: #93c5fd; box-shadow: 0 4px 12px rgba(37,99,235,.10); }
    .card-top { display: flex; align-items: flex-start; justify-content: space-between;
      gap: 8px; margin-bottom: 10px; }
    .card-resume { font-size: 15px; font-weight: 600; color: #1d4ed8; word-break: break-all; }
    .verdict-badge { flex-shrink: 0; font-size: 11px; font-weight: 700; padding: 3px 8px;
      border-radius: 20px; letter-spacing: .07em; text-transform: uppercase; }
    .verdict-REJ  { background: #fee2e2; color: #b91c1c; }
    .verdict-REV  { background: #fde68a; color: #78350f; }
    .verdict-ACC  { background: #dcfce7; color: #15803d; }
    .verdict-PASS { background: #dcfce7; color: #15803d; }
    .verdict-FAIL { background: #fee2e2; color: #b91c1c; }
    .verdict-UNK  { background: #f3f4f6; color: #6b7280; }
    .badge { flex-shrink: 0; font-size: 11px; font-weight: 700; padding: 2px 7px;
      border-radius: 20px; letter-spacing: .05em; }
    .badge-critical { background: #fef2f2; color: #b91c1c; }
    .badge-degraded { background: #fef3c7; color: #78350f; }
    .badge-hit      { background: #eff6ff; color: #1d4ed8; }
    .badge-failed   { background: #f3f4f6; color: #374151; }
    .card-badges { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 8px; }
    .card-meta { font-size: 13px; color: #6b7280; display: flex; flex-wrap: wrap; gap: 12px; }
    .card-meta span { display: flex; align-items: center; gap: 4px; }
    .meta-label { font-weight: 600; color: #9ca3af; font-size: 11px;
      text-transform: uppercase; letter-spacing: .05em; }
    .card-time { font-size: 12px; color: #9ca3af; margin-top: 10px; }
    footer { margin-top: 56px; padding-top: 20px; border-top: 1px solid #e5e7eb;
      font-size: 12px; color: #9ca3af; text-align: center; }
    code { font-family: 'D2Coding','Fira Code','Consolas',monospace;
      font-size: 12px; background: #f3f4f6; padding: 1px 5px; border-radius: 3px; }
    @media (max-width: 600px) {
      .page-wrap { padding: 24px 14px 60px; }
      header h1 { font-size: 20px; }
      .cards { grid-template-columns: 1fr; }
    }
    @media (prefers-color-scheme: dark) {
      body { background: #0f172a; color: #f1f5f9; }
      header { border-bottom-color: #334155; }
      header h1 { color: #f1f5f9; }
      header p { color: #94a3b8; }
      .empty-state { background: #1e293b; border-color: #475569; }
      .empty-state h2 { color: #cbd5e1; }
      .card { background: #1e293b; border-color: #334155; }
      .card:hover { border-color: #3b82f6; }
      .card-resume { color: #93c5fd; }
      .card-meta { color: #94a3b8; }
      .card-time { color: #64748b; }
      footer { border-top-color: #334155; }
      code { background: #334155; }
    }
  </style>
</head>
<body>
<div class="page-wrap">
  <header>
    <h1>이력서 검수 결과</h1>
    <p>Korean IT Resume Review &mdash; 로컬 실행 결과 &nbsp;|&nbsp; <code>resume-reviewer-agent</code></p>
  </header>
HTML_HEAD

  TOTAL_COUNT=$(( ${#REPORTS[@]} + ${#CRASHED_DIRS[@]} ))
  if [[ "$TOTAL_COUNT" -eq 0 ]]; then
    cat <<'EMPTY'
  <div class="empty-state">
    <h2>아직 실행된 리뷰가 없습니다</h2>
    <p>아래 명령어로 첫 번째 검수를 시작하세요.</p>
    <pre>bash run.sh path/to/resume.pdf</pre>
  </div>
EMPTY
  else
    COUNT="${TOTAL_COUNT}"
    echo "  <div class=\"runs-header\">"
    echo "    <h2>검수 이력</h2>"
    echo "    <span class=\"count\">${COUNT}건</span>"
    echo "  </div>"
    echo "  <div class=\"cards\">"

    for REPORT in "${REPORTS[@]}"; do
      RUN_DIR="$(dirname "$REPORT")"
      RUN_ID="$(basename "$RUN_DIR")"

      # 메타데이터 추출
      RAW_VERDICT="$(extract_meta "$REPORT" "verdict")"
      TIER="$(extract_meta "$REPORT" "tier")"
      LEVEL="$(extract_meta "$REPORT" "level")"
      RESUME_FILE="$(extract_meta "$REPORT" "resume")"

      # 추가 메타데이터: critical_count, degraded, hit_rate
      CRITICAL_COUNT="$(grep -c -iE 'CRITICAL|🔴|\[C[0-9]+\]' "$REPORT" 2>/dev/null || true)"
      DEGRADED="false"
      if head -100 "$REPORT" 2>/dev/null | grep -qiE '재시도|retry_count[[:space:]]*>=[[:space:]]*2|graceful degradation'; then
        DEGRADED="true"
      fi
      HIT_RATE="$(grep -m1 -oE '예측 적중률[[:space:]]*:[[:space:]]*[0-9]+/[0-9]+' "$REPORT" 2>/dev/null \
        | sed 's/예측 적중률[[:space:]]*:[[:space:]]*//' || true)"

      # fallback: 빈 값 처리
      [[ -z "$TIER" ]]        && TIER="—"
      [[ -z "$LEVEL" ]]       && LEVEL="—"
      [[ -z "$RESUME_FILE" ]] && RESUME_FILE="${RUN_ID}"

      V_CLASS="$(verdict_class "$RAW_VERDICT")"
      V_LABEL="$(verdict_label "$RAW_VERDICT")"
      TS="$(format_time "$RUN_ID")"

      # report.html 경로 (reviews/RUN_ID/report.html)
      REL_PATH="${RUN_ID}/report.html"

      # 배지 HTML 조립
      BADGES_HTML=""
      if [[ -n "$CRITICAL_COUNT" && "$CRITICAL_COUNT" -gt 0 ]]; then
        BADGES_HTML="${BADGES_HTML}<span class=\"badge badge-critical\">CRITICAL: ${CRITICAL_COUNT}</span>"
      fi
      if [[ "$DEGRADED" == "true" ]]; then
        BADGES_HTML="${BADGES_HTML}<span class=\"badge badge-degraded\">⚠️ 재시도</span>"
      fi
      if [[ -n "$HIT_RATE" ]]; then
        BADGES_HTML="${BADGES_HTML}<span class=\"badge badge-hit\">예측 적중: ${HIT_RATE}</span>"
      fi

      cat <<CARD
    <a class="card" href="${REL_PATH}">
      <div class="card-top">
        <span class="card-resume">$(basename "$RESUME_FILE")</span>
        <span class="verdict-badge verdict-${V_CLASS}">${V_LABEL}</span>
      </div>
      <div class="card-meta">
        <span><span class="meta-label">Tier</span> ${TIER}</span>
        <span><span class="meta-label">Level</span> ${LEVEL}</span>
      </div>
      $(if [[ -n "$BADGES_HTML" ]]; then echo "<div class=\"card-badges\">${BADGES_HTML}</div>"; fi)
      <div class="card-time">${TS}</div>
    </a>
CARD
    done

    # 실패(크래시) run 카드 출력
    for CRASHED_DIR in "${CRASHED_DIRS[@]:-}"; do
      [[ -z "$CRASHED_DIR" ]] && continue
      CRASHED_ID="$(basename "$CRASHED_DIR")"
      CRASHED_TS="$(format_time "$CRASHED_ID")"
      STDERR_REL="${CRASHED_ID}/claude-stderr.log"
      cat <<CRASHED_CARD
    <a class="card" href="${STDERR_REL}" style="opacity:.75;">
      <div class="card-top">
        <span class="card-resume">${CRASHED_ID}</span>
        <span class="verdict-badge verdict-UNK">실패</span>
      </div>
      <div class="card-badges"><span class="badge badge-failed">❌ 실패</span></div>
      <div class="card-time">${CRASHED_TS}</div>
    </a>
CRASHED_CARD
    done

    echo "  </div>"
  fi

  echo "  <footer>생성됨: ${GEN_TIME} &nbsp;|&nbsp; resume-reviewer-agent local MVP</footer>"
  echo "</div>"
  echo "</body>"
  echo "</html>"
} > "$OUT_FILE"

echo "index.html 생성 완료: ${OUT_FILE}  (${#REPORTS[@]}건)"
