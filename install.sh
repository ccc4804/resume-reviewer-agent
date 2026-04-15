#!/usr/bin/env bash
# resume-reviewer-agent — 원클릭 설치 스크립트
# 에이전트를 ~/.claude/agents/ 로 복사하고 의존성을 확인합니다.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_AGENTS_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/agents"

echo "════════════════════════════════════════════"
echo " Resume Reviewer v2 — 로컬 MVP 설치"
echo "════════════════════════════════════════════"

# 1. 의존성 체크
echo ""
echo "[1/4] 의존성 확인 중..."

MISSING=()

if ! command -v claude >/dev/null 2>&1; then
  MISSING+=("claude (Claude Code CLI): https://claude.ai/claude-code")
fi

if ! command -v pandoc >/dev/null 2>&1; then
  MISSING+=("pandoc: brew install pandoc (macOS) | apt install pandoc (Linux) | choco install pandoc (Windows)")
fi

if ! command -v python3 >/dev/null 2>&1; then
  MISSING+=("python3: 일반적으로 기본 설치되어 있어야 합니다.")
fi

if [[ ${#MISSING[@]} -gt 0 ]]; then
  echo "❌ 누락된 의존성:"
  for m in "${MISSING[@]}"; do
    echo "   - $m"
  done
  exit 1
fi

echo "   ✅ claude, pandoc, python3 모두 확인됨"

# 2. Pandoc 버전 확인 (>= 2.19)
PANDOC_VER=$(pandoc --version | head -1 | awk '{print $2}')
PANDOC_MAJ="${PANDOC_VER%%.*}"
_rest="${PANDOC_VER#*.}"
PANDOC_MIN="${_rest%%.*}"
if [[ "$PANDOC_MAJ" -lt 2 ]] || { [[ "$PANDOC_MAJ" -eq 2 ]] && [[ "$PANDOC_MIN" -lt 19 ]]; }; then
  echo "⚠️  Pandoc $PANDOC_VER 감지 - v2.19+ 권장 (--embed-resources 지원)"
  echo "   업그레이드: brew upgrade pandoc | apt install --only-upgrade pandoc"
fi

# 3. 에이전트 디렉토리 생성 + 복사
echo ""
echo "[2/4] 에이전트 설치 위치: $CLAUDE_AGENTS_DIR"
mkdir -p "$CLAUDE_AGENTS_DIR"

AGENT_COUNT=0
for f in "$SCRIPT_DIR/v2/agents/"*.md "$SCRIPT_DIR/v2/coordinator/"*.md; do
  if [[ -f "$f" ]]; then
    cp -v "$f" "$CLAUDE_AGENTS_DIR/"
    AGENT_COUNT=$((AGENT_COUNT + 1))
  fi
done
echo "   ✅ ${AGENT_COUNT}개 에이전트 파일 복사 완료"

# 4. Rubric 및 Contract 파일 위치 안내 (에이전트 내부에서 상대 경로로 참조)
echo ""
echo "[3/4] Rubric/Contract 파일은 원본 경로 유지 (에이전트가 상대 경로로 참조)"
echo "   프로젝트 위치: $SCRIPT_DIR"
echo "   ⚠️  에이전트를 이 프로젝트 루트 디렉토리에서 호출해야 합니다."

# 5. 실행 권한
echo ""
echo "[4/4] 실행 권한 부여"
chmod +x "$SCRIPT_DIR/scripts/review-resume.sh"
chmod +x "$SCRIPT_DIR/viewer/gen-index.sh"
chmod +x "$SCRIPT_DIR/scripts/progress-monitor.py" 2>/dev/null || true
echo "   ✅ scripts/review-resume.sh, viewer/gen-index.sh, scripts/progress-monitor.py 실행 가능"

# 완료
echo ""
echo "════════════════════════════════════════════"
echo " ✅ 설치 완료"
echo "════════════════════════════════════════════"
echo ""
echo "사용 예시:"
echo "  cd $SCRIPT_DIR"
echo "  ./scripts/review-resume.sh ~/Downloads/my-resume.md"
echo "  ./scripts/review-resume.sh my-resume.md --tier bigtech --senior"
echo "  ./scripts/review-resume.sh my-resume.md --jd ~/jd.txt"
echo ""
echo "전체 옵션 및 문제 해결: README_LOCAL_MVP.md 참고"
