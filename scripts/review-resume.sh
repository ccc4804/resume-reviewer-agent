#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REVIEWS_DIR="${PROJECT_DIR}/reviews"
PROMPT_TEMPLATE="${SCRIPT_DIR}/prompt-template.md"
VIEWER_CSS="${PROJECT_DIR}/viewer/style.css"

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS] <resume_path>
   or: $(basename "$0") <resume_path> [OPTIONS]
   (옵션과 이력서 경로는 임의 순서 허용)

Options:
  --full                                    전체 기능 활성화 (tier=ranked + 모든 리뷰 차원 통합)
                                            단일 명령으로 가장 포괄적인 리뷰 실행
  --tier bigtech|midtier|both|ranked|auto   Company tier target (default: auto)
  --junior                                  Evaluate as junior candidate
  --mid                                     Evaluate as mid-level candidate
  --senior                                  Evaluate as senior candidate
  --no-junior                               Suppress junior-specific checks
  --jd <path_or_text>                       Job description file path or inline text
  --no-open                                 Do not open report in browser after generation
  --list                                    List all past reviews sorted by modification time
  --clean                                   Prompt to delete past review directories
  -h, --help                                Show this help message

Examples:
  # 모든 기능 활성화 (가장 포괄적 단일 실행)
  $(basename "$0") my-resume.md --full

  # --full + JD
  $(basename "$0") my-resume.md --full --jd ~/jd.txt

  # 세부 제어
  $(basename "$0") my-resume.md --tier bigtech --senior
EOF
}

# ---- Portable hash helper ----
_hash8() {
  if command -v md5sum >/dev/null 2>&1; then
    printf '%s' "$1" | md5sum | cut -c1-8
  elif command -v md5 >/dev/null 2>&1; then
    printf '%s' "$1" | md5 | cut -c1-8
  elif command -v shasum >/dev/null 2>&1; then
    printf '%s' "$1" | shasum -a 256 | cut -c1-8
  else
    printf '%s' "$1" | cksum | cut -d' ' -f1 | cut -c1-8
  fi
}

check_deps() {
  if ! command -v claude &>/dev/null; then
    echo "ERROR: 'claude' CLI not found on PATH."
    echo "Install Claude Code: https://claude.ai/claude-code"
    exit 1
  fi
  if ! command -v pandoc &>/dev/null; then
    echo "ERROR: 'pandoc' not found on PATH."
    echo "Install Pandoc:"
    echo "  macOS:   brew install pandoc"
    echo "  Ubuntu:  sudo apt install pandoc"
    echo "  Windows: choco install pandoc"
    exit 1
  fi

  # Pandoc version >= 2.19 for --embed-resources
  PANDOC_VER="$(pandoc --version | head -1 | awk '{print $2}')"
  PANDOC_MAJ="${PANDOC_VER%%.*}"
  PANDOC_MIN="${PANDOC_VER#*.}"; PANDOC_MIN="${PANDOC_MIN%%.*}"
  if [[ "$PANDOC_MAJ" -lt 2 ]] || { [[ "$PANDOC_MAJ" -eq 2 ]] && [[ "$PANDOC_MIN" -lt 19 ]]; }; then
    echo "❌ Pandoc ${PANDOC_VER} detected. v2.19+ required for --embed-resources." >&2
    echo "   Upgrade: brew upgrade pandoc  OR  apt install --only-upgrade pandoc" >&2
    exit 1
  fi

  # Coordinator agent present
  AGENT_FILE="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/agents/resume-reviewer-coordinator.md"
  if [[ ! -f "$AGENT_FILE" ]]; then
    echo "❌ Agent not found: $AGENT_FILE" >&2
    echo "   Install v2 agents: cp v2/agents/*.md v2/coordinator/*.md ~/.claude/agents/" >&2
    exit 1
  fi
}

list_reviews() {
  if [[ ! -d "${REVIEWS_DIR}" ]] || [[ -z "$(ls -A "${REVIEWS_DIR}" 2>/dev/null)" ]]; then
    echo "No past reviews found in ${REVIEWS_DIR}"
    return
  fi
  # Regenerate index then open in browser
  if [[ -x "${SCRIPT_DIR}/../viewer/gen-index.sh" ]]; then
    "${SCRIPT_DIR}/../viewer/gen-index.sh" "${REVIEWS_DIR}" || echo "⚠️ index 생성 실패 (비치명)" >&2
  fi
  INDEX_HTML="${REVIEWS_DIR}/index.html"
  if [[ -f "$INDEX_HTML" ]]; then
    open_file "$INDEX_HTML"
  else
    echo "Past reviews (newest first):"
    ls -lt "${REVIEWS_DIR}" | awk 'NR>1 && $NF !~ /^\./ { print NR-1". "$NF }'
  fi
}

clean_reviews() {
  if [[ ! -d "${REVIEWS_DIR}" ]] || [[ -z "$(ls -A "${REVIEWS_DIR}" 2>/dev/null)" ]]; then
    echo "No past reviews to clean."
    return
  fi
  echo "The following review directories will be considered for deletion:"
  ls "${REVIEWS_DIR}"
  printf "\nDelete ALL reviews? [y/N] "
  read -r answer
  if [[ "${answer}" =~ ^[Yy]$ ]]; then
    rm -rf "${REVIEWS_DIR:?}"/*
    echo "All reviews deleted."
  else
    echo "Cancelled."
  fi
}

open_file() {
  local path="$1"
  if [[ "$(uname)" == "Darwin" ]]; then
    open "${path}"
  elif command -v xdg-open &>/dev/null; then
    xdg-open "${path}"
  elif command -v start &>/dev/null; then
    start "${path}"
  else
    echo "INFO: Cannot auto-open report. Open manually: ${path}"
  fi
}

# ---- Argument parsing ----
RESUME_PATH=""
TIER="auto"
LEVEL_FLAG=""
JD_ARG=""
NO_OPEN=false
FULL_MODE=false
TIER_EXPLICITLY_SET=""

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

RESUME_PATH=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --full)      FULL_MODE=true ;;
    --tier)
      shift
      TIER="${1:?ERROR: --tier requires a value (bigtech|midtier|both|ranked|auto)}"
      TIER_EXPLICITLY_SET=true
      ;;
    --junior)    LEVEL_FLAG="junior" ;;
    --mid)       LEVEL_FLAG="mid" ;;
    --senior)    LEVEL_FLAG="senior" ;;
    --no-junior) LEVEL_FLAG="no-junior" ;;
    --jd)
      shift
      JD_ARG="${1:?ERROR: --jd requires a file path or text}"
      ;;
    --no-open)   NO_OPEN=true ;;
    --list)      list_reviews; exit 0 ;;
    --clean)     clean_reviews; exit 0 ;;
    --help|-h)   usage; exit 0 ;;
    --*)
      echo "ERROR: Unknown option: $1"
      usage
      exit 1
      ;;
    *)
      # Positional argument = resume file path
      if [[ -n "${RESUME_PATH}" ]]; then
        echo "ERROR: Multiple resume paths given ('${RESUME_PATH}' and '$1'). Only one is allowed."
        usage
        exit 1
      fi
      RESUME_PATH="$1"
      ;;
  esac
  shift
done

if [[ "${FULL_MODE}" == "true" ]]; then
  if [[ -z "${TIER_EXPLICITLY_SET:-}" ]]; then
    TIER="ranked"
  else
    echo "⚠️  --full + --tier ${TIER} 동시 지정: 명시적 --tier 값을 우선합니다" >&2
  fi

  echo ""
  echo "────────────────────────────────────────────"
  echo " 🎯 --full 모드: 전체 기능 활성화"
  echo "────────────────────────────────────────────"
  echo "  ✓ tier=${TIER} (Blind 2026 전체 40+ 회사)"
  echo "  ✓ Experience level 자동 감지"
  echo "  ✓ 한국어 맥락/문맥/단어 검토"
  echo "  ✓ 9섹션 통합 리포트"
  if [[ -n "${JD_ARG:-}" ]]; then
    echo "  ✓ JD 기반 매칭: ${JD_ARG}"
  else
    echo "  ⓘ JD 미제공 (--jd 옵션으로 추가 가능)"
  fi
  echo ""
  echo "  ⚠️ 예상 토큰 비용: 일반 실행 대비 ~2배 (ranked 모드)"
  echo "────────────────────────────────────────────"
  echo ""
fi

check_deps

# ---- Validate resume file ----
if [[ -z "${RESUME_PATH}" ]]; then
  echo "ERROR: No resume file specified."
  usage
  exit 1
fi

if [[ ! -f "${RESUME_PATH}" ]]; then
  echo "ERROR: Resume file not found: ${RESUME_PATH}"
  exit 1
fi

if [[ ! -r "${RESUME_PATH}" ]]; then
  echo "ERROR: Resume file is not readable: ${RESUME_PATH}"
  exit 1
fi

RESUME_ABS="$(cd "$(dirname "${RESUME_PATH}")" && pwd)/$(basename "${RESUME_PATH}")"

# ---- Generate run_id ----
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
SHA8="$(_hash8 "${RESUME_ABS}")"
if [[ -z "${SHA8}" ]]; then
  echo "ERROR: Failed to compute hash for run_id. Cannot proceed." >&2
  exit 1
fi
RUN_ID="${TIMESTAMP}-${SHA8}"
RUN_DIR="${REVIEWS_DIR}/${RUN_ID}"

mkdir -p "${RUN_DIR}"

# ---- Copy resume to run directory ----
EXT="${RESUME_PATH##*.}"
if [[ "${EXT}" == "md" ]]; then
  RESUME_COPY="${RUN_DIR}/resume.md"
else
  RESUME_COPY="${RUN_DIR}/resume.${EXT}"
fi
cp "${RESUME_ABS}" "${RESUME_COPY}"

# ---- Build prompt from template ----
if [[ ! -f "${PROMPT_TEMPLATE}" ]]; then
  echo "ERROR: Prompt template not found: ${PROMPT_TEMPLATE}"
  exit 1
fi

LEVEL_DISPLAY="${LEVEL_FLAG:-auto}"
JD_DISPLAY="${JD_ARG:-none}"

# Use Python3 for safe substitution (handles |, &, newlines in values)
if command -v python3 >/dev/null 2>&1; then
  PROMPT="$(RESUME_PATH="${RESUME_COPY}" TIER="${TIER}" LEVEL_FLAG="${LEVEL_DISPLAY}" JD_ARG="${JD_DISPLAY}" \
    python3 - "${PROMPT_TEMPLATE}" <<'PYEOF'
import sys, os
with open(sys.argv[1], 'r', encoding='utf-8') as f:
    tpl = f.read()
for key in ('RESUME_PATH', 'TIER', 'LEVEL_FLAG', 'JD_ARG'):
    val = os.environ.get(key, '')
    tpl = tpl.replace('{{' + key + '}}', val)
sys.stdout.write(tpl)
PYEOF
  )"
else
  # Fallback: awk-based substitution (safe for values without backslash sequences)
  PROMPT="$(awk \
    -v rp="${RESUME_COPY}" \
    -v ti="${TIER}" \
    -v lf="${LEVEL_DISPLAY}" \
    -v jd="${JD_DISPLAY}" \
    '{
      gsub(/\{\{RESUME_PATH\}\}/, rp);
      gsub(/\{\{TIER\}\}/, ti);
      gsub(/\{\{LEVEL_FLAG\}\}/, lf);
      gsub(/\{\{JD_ARG\}\}/, jd);
      print
    }' "${PROMPT_TEMPLATE}")"
fi

# ---- Invoke Claude ----
REPORT_TMP="${RUN_DIR}/final-report.md.tmp"
REPORT_FINAL="${RUN_DIR}/final-report.md"
REPORT_HTML="${RUN_DIR}/report.html"
TMP_REPORT="${REPORT_TMP}"

# ---- ERR trap: clean up incomplete runs ----
_cleanup() {
  local code=$1
  [[ -f "${TMP_REPORT:-}" ]] && rm -f "${TMP_REPORT}"
  if [[ -n "${RUN_DIR:-}" && -d "${RUN_DIR}" && ! -f "${RUN_DIR}/final-report.md" ]]; then
    rm -rf "${RUN_DIR}"
    echo "🧹 Cleaned up incomplete run: ${RUN_DIR}" >&2
  fi
  exit "$code"
}
trap '_cleanup $?' ERR

echo "Running resume review (run_id: ${RUN_ID}) ..."

# Resolve timeout command (GNU coreutils timeout or macOS gtimeout)
CLAUDE_TIMEOUT="${CLAUDE_TIMEOUT:-600}"
if command -v timeout >/dev/null 2>&1; then
  TIMEOUT_CMD=(timeout "${CLAUDE_TIMEOUT}")
elif command -v gtimeout >/dev/null 2>&1; then
  TIMEOUT_CMD=(gtimeout "${CLAUDE_TIMEOUT}")
else
  TIMEOUT_CMD=()
fi

# Detect stream-json support
CLAUDE_STREAM_SUPPORTED=false
if claude --help 2>&1 | grep -q "stream-json"; then
  CLAUDE_STREAM_SUPPORTED=true
fi

PROGRESS_MONITOR="${SCRIPT_DIR}/progress-monitor.py"

if [[ "$CLAUDE_STREAM_SUPPORTED" == "true" ]] && [[ -x "$PROGRESS_MONITOR" ]]; then
  # Pre-flight advisory
  echo "⏳ 실행 시작. 예상 소요 시간:" >&2
  echo "   • 일반 모드: 2-4분" >&2
  echo "   • --full (tier=ranked) 모드: 4-8분" >&2
  echo "   • 첫 실행: 추가 30-90초 캐시 워밍업" >&2
  echo "   진행 상황은 아래에 실시간 표시됩니다." >&2
  echo "" >&2
  ${TIMEOUT_CMD[@]+"${TIMEOUT_CMD[@]}"} claude --dangerously-skip-permissions --output-format stream-json --verbose -p "${PROMPT}" < /dev/null 2>"${RUN_DIR}/claude-stderr.log" \
    | python3 "$PROGRESS_MONITOR" > "${REPORT_TMP}" || {
    echo "❌ Claude invocation failed. Check: ${RUN_DIR}/claude-stderr.log" >&2
    echo "   Possible causes: auth not configured, network error, agent missing, timeout (${CLAUDE_TIMEOUT}s)" >&2
    exit 2
  }
else
  # Fallback: text mode with simple elapsed-time display
  echo "⏳ 실행 중 (stream-json 미지원, 기본 모드)... 2-5분 예상됩니다." >&2
  ${TIMEOUT_CMD[@]+"${TIMEOUT_CMD[@]}"} claude --dangerously-skip-permissions --output-format text -p "${PROMPT}" < /dev/null > "${REPORT_TMP}" 2>"${RUN_DIR}/claude-stderr.log" &
  CLAUDE_PID=$!

  # Simple spinner fallback
  START=$(date +%s)
  SPIN_IDX=0
  SPIN_CHARS=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  while kill -0 "$CLAUDE_PID" 2>/dev/null; do
    NOW=$(date +%s)
    ELAPSED=$((NOW - START))
    MM=$((ELAPSED / 60))
    SS=$((ELAPSED % 60))
    BYTES=$(wc -c < "${REPORT_TMP}" 2>/dev/null || echo 0)
    printf "\r\033[K%s [%02d:%02d] claude 실행 중... (%d bytes)" "${SPIN_CHARS[$SPIN_IDX]}" "$MM" "$SS" "$BYTES" >&2
    SPIN_IDX=$(( (SPIN_IDX + 1) % 10 ))
    sleep 0.5
  done
  wait "$CLAUDE_PID" || {
    echo "" >&2
    echo "❌ Claude invocation failed. Check: ${RUN_DIR}/claude-stderr.log" >&2
    exit 2
  }
  echo "" >&2
fi

# ---- Atomic rename ----
mv "${REPORT_TMP}" "${REPORT_FINAL}"

# ---- Generate HTML via Pandoc ----
PANDOC_ARGS=(
  "${REPORT_FINAL}"
  --standalone
  --embed-resources
  --toc
  --toc-depth=3
  --highlight-style=pygments
  --metadata "title=이력서 검수 결과"
  -o "${REPORT_HTML}"
)

# Attach custom CSS only if the file exists
if [[ -f "${VIEWER_CSS}" ]]; then
  PANDOC_ARGS+=(--css="${VIEWER_CSS}")
fi

pandoc "${PANDOC_ARGS[@]}"

# ---- Severity post-process ----
FINAL_MD="${REPORT_FINAL}"
python3 - "$REPORT_HTML" <<'PYEOF'
import sys, re
path = sys.argv[1]
with open(path, 'r', encoding='utf-8') as f:
    html = f.read()

patterns = [
    (r'(<h3[^>]*?)(>)(\s*(?:<[^>]+>\s*)*(?:🔴|\[C\d+\]|CRITICAL).*?</h3>)', r'\1 class="critical"\2\3'),
    (r'(<h3[^>]*?)(>)(\s*(?:<[^>]+>\s*)*(?:🟠|\[M\d+\]|MAJOR).*?</h3>)', r'\1 class="major"\2\3'),
    (r'(<h3[^>]*?)(>)(\s*(?:<[^>]+>\s*)*(?:🟡|\[m\d+\]|MINOR).*?</h3>)', r'\1 class="minor"\2\3'),
    (r'(<h3[^>]*?)(>)(\s*(?:<[^>]+>\s*)*(?:✅|강점).*?</h3>)', r'\1 class="strength"\2\3'),
]
for pat, rep in patterns:
    html = re.sub(pat, rep, html, flags=re.IGNORECASE)

# 1. Collapse whitespace inside heading text (fix TOC overlap bug)
#    Match <h1>..<h6> and <a> links inside nav#TOC; replace \n with single space
import re as _re2, html as _html2

def collapse_ws_in_tag(match):
    open_tag, content, close_tag = match.group(1), match.group(2), match.group(3)
    # Preserve HTML tags inside, just collapse whitespace-only runs in text nodes
    # Simplest: replace multiple whitespaces (including newlines) with single space
    cleaned = _re2.sub(r'\s+', ' ', content).strip()
    return f'{open_tag}{cleaned}{close_tag}'

# Clean headings
html_text = html
html_text = _re2.sub(r'(<h[1-6][^>]*>)(.*?)(</h[1-6]>)', collapse_ws_in_tag, html_text, flags=_re2.DOTALL)

# Clean TOC links (nav#TOC a)
def clean_toc_link(m):
    return f'{m.group(1)}{_re2.sub(r"\s+", " ", m.group(2)).strip()}{m.group(3)}'

# Only target links inside nav#TOC
toc_match = _re2.search(r'(<nav[^>]+id="TOC"[^>]*>)(.*?)(</nav>)', html_text, _re2.DOTALL)
if toc_match:
    toc_before, toc_body, toc_after = toc_match.group(1), toc_match.group(2), toc_match.group(3)
    toc_body_clean = _re2.sub(r'(<a[^>]*>)(.*?)(</a>)', clean_toc_link, toc_body, flags=_re2.DOTALL)
    html_text = html_text.replace(toc_match.group(0), toc_before + toc_body_clean + toc_after)

html = html_text

# Wrap every <table> in .table-wrapper for mobile overflow scroll
html = re.sub(r'<table(\s[^>]*)?>', r'<div class="table-wrapper"><table\1>', html)
html = html.replace('</table>', '</table></div>')

# Line-ref styling: L.42 / L.42-45 / (L.42) / (line 42)
html = re.sub(r'\b(L\.\d+(?:-\d+)?)\b', r'<span class="line-ref">\1</span>', html)
html = re.sub(r'\(line\s+(\d+(?:-\d+)?)\)', r'(<span class="line-ref">L.\1</span>)', html, flags=re.IGNORECASE)

# Remove coordinator metadata paragraphs (internal debug info, not for end users)
# Handles both single-<p>-with-<br/> and multi-<p> formats
html_text = html
html_text = re.sub(
    r'<p>(?:<br\s*/?>)?\s*<strong>Experience Level</strong>[\s\S]*?</p>\s*',
    '',
    html_text,
    count=1,
    flags=re.IGNORECASE
)
# Fallback: consecutive bold-paragraph format
html_text = re.sub(
    r'(?:<p><strong>(?:Experience Level|Tier|JD Mode|Use Rubric)</strong>[^<]*</p>\s*){2,}',
    '',
    html_text,
    count=1,
    flags=re.IGNORECASE
)
html = html_text

with open(path, 'w', encoding='utf-8') as f:
    f.write(html)
print(f"Post-processed: {path}", file=sys.stderr)
PYEOF

# ---- VERDICT hero injection ----
# Extract VERDICT (raw, unescaped)
VERDICT_LINE="$(grep -m1 -E '^\*\*?VERDICT' "${FINAL_MD}" | head -1)"
VERDICT_CLS=UNK
case "$VERDICT_LINE" in
  *REJECT*)         VERDICT_CLS=REJ ;;
  *REVISE*)         VERDICT_CLS=REV ;;
  *ACCEPT*WITH*)    VERDICT_CLS=AWR ;;
  *ACCEPT*)         VERDICT_CLS=ACC ;;
esac

# Sanitized injection via Python
VERDICT_LINE="$VERDICT_LINE" VERDICT_CLS="$VERDICT_CLS" \
python3 - "$REPORT_HTML" <<'PYEOF'
import sys, os, re, html as _html
path = sys.argv[1]
verdict_line = os.environ.get('VERDICT_LINE', '').strip()
verdict_cls = os.environ.get('VERDICT_CLS', 'UNK').strip()

# Strip all ** (markdown bold markers) and leading list markers; escape for HTML
clean = re.sub(r'\*{1,2}', '', verdict_line).strip()
clean = re.sub(r'^[-*]\s*', '', clean).strip()
safe_line = _html.escape(clean)

hero = (
  '<div class="verdict-hero verdict-hero-' + verdict_cls + '">\n'
  '  <div class="verdict-disclaimer">⚠️ 이 리뷰는 AI 자동 검수 결과입니다. 1회 의견이며 최종 판단은 본인의 몫입니다.</div>\n'
  '  <div class="verdict-main">' + safe_line + '</div>\n'
  '</div>\n'
  '<div id="severity-filter-bar"></div>\n'
)

with open(path, 'r', encoding='utf-8') as f:
    html_text = f.read()

# Add lang="ko" if missing
html_text = re.sub(r'<html(\s[^>]*)?>', lambda m: '<html lang="ko"' + (m.group(1) or '') + '>', html_text, count=1)
# Strip xmlns if present (not needed for HTML5)
html_text = re.sub(r'\s+xmlns="http://www\.w3\.org/1999/xhtml"', '', html_text, count=1)

if '</header>' in html_text:
    # Inject right after the closing </header> tag
    html_text = html_text.replace('</header>', '</header>\n' + hero, 1)
elif '<body>' in html_text:
    html_text = html_text.replace('<body>', '<body>\n' + hero, 1)

with open(path, 'w', encoding='utf-8') as f:
    f.write(html_text)
PYEOF

# ---- Inject viewer.js ----
cp "${SCRIPT_DIR}/../viewer/viewer.js" "${RUN_DIR}/viewer.js"

python3 - "$REPORT_HTML" <<'PYEOF'
import sys
path = sys.argv[1]
with open(path, 'r', encoding='utf-8') as f:
    html = f.read()
script_tag = '<script src="viewer.js" defer></script>'
if script_tag not in html:
    html = html.replace('</head>', f'{script_tag}\n</head>', 1)
with open(path, 'w', encoding='utf-8') as f:
    f.write(html)
PYEOF

# ---- Wrap TOC + content in .main-layout flex container ----
python3 - "$REPORT_HTML" <<'PYEOF'
import sys, re

path = sys.argv[1]
with open(path, 'r', encoding='utf-8') as f:
    html_text = f.read()

# Structure:
#   <body>
#     <header> (full)
#     <verdict-hero> (full)
#     <severity-filter-bar> (full, sticky)
#     <div class="main-layout">
#       <nav id="TOC">...</nav>
#       <div class="content-column">...content...</div>
#     </div>
#   </body>

toc_match = re.search(r'<nav[^>]+id="TOC"[^>]*>[\s\S]*?</nav>', html_text)
if toc_match:
    toc_html = toc_match.group(0)
    # Everything after </nav> until </body> = content
    after_toc = html_text[toc_match.end():]
    body_end = after_toc.find('</body>')
    content_html = after_toc[:body_end] if body_end != -1 else after_toc
    rest_after_body = after_toc[body_end:] if body_end != -1 else ''

    # Remove original TOC + content from html_text
    prefix = html_text[:toc_match.start()]

    # Reconstruct with wrapper
    new_body = (
        prefix
        + '<div class="main-layout">\n'
        + toc_html + '\n'
        + '<div class="content-column">\n'
        + content_html
        + '\n</div>\n'
        + '</div>\n'
        + rest_after_body
    )
    html_text = new_body

    with open(path, 'w', encoding='utf-8') as f:
        f.write(html_text)
    print(f"main-layout wrap applied: {path}", file=sys.stderr)
else:
    print("No nav#TOC found — skipping main-layout wrap", file=sys.stderr)
PYEOF

# ---- Regenerate index ----
if [[ -x "${SCRIPT_DIR}/../viewer/gen-index.sh" ]]; then
  "${SCRIPT_DIR}/../viewer/gen-index.sh" "${REVIEWS_DIR}" || echo "⚠️ index 생성 실패 (비치명)" >&2
fi

# ---- Open report ----
if [[ "${NO_OPEN}" == false ]]; then
  open_file "${REPORT_HTML}"
fi

echo "Review complete. Report: ${REPORT_HTML}"
