#!/usr/bin/env bash
set -o pipefail

# Safe command runner (public template)
# - blocks risky commands by default
# - requires explicit approval for high-risk operations
# - redacts common secrets in output

sanitize_output() {
  local s="$1"
  python3 - "$s" <<'PY'
import re, sys
s = sys.argv[1] if len(sys.argv) > 1 else ""
patterns = [
    (r"\b(?:gho|ghp|ghu)_[A-Za-z0-9_]{20,}\b", "[GH_TOKEN_REDACTED]"),
    (r"\bsk-[A-Za-z0-9]{20,}\b", "[OPENAI_KEY_REDACTED]"),
    (r"\bxox[baprs]-[A-Za-z0-9-]+\b", "[SLACK_TOKEN_REDACTED]"),
    (r"\bAKIA[0-9A-Z]{16}\b", "[AWS_KEY_REDACTED]"),
    (r"\b(?:token|password|apikey|api_key|secret)\s*[:=]\s*['\"]?[^'\"\s]+['\"]?", "[REDACTED_SECRET]"),
]
for p, r in patterns:
    s = re.sub(p, r, s)
print(s)
PY
}

if [ "$#" -eq 0 ]; then
  echo "원인 요약: 실행할 명령이 없습니다."
  echo "영향: 요청 작업을 진행할 수 없습니다."
  echo "다음 액션: 실행할 명령을 다시 지정하세요."
  exit 2
fi

# default blocklist (template)
if [ "${SAFE_EXEC_ALLOW_DANGEROUS:-0}" != "1" ]; then
  cmdline="$*"
  for p in "rm -rf" "mkfs" "dd if=" "/dev/sd" "launchctl bootout" "launchctl bootstrap" "chmod 777" ":(){ :|:& };:" "kill -9"; do
    if printf "%s" "$cmdline" | grep -q -- "$p"; then
      echo "원인 요약: 위험한 명령이 감지되어 기본 실행이 중단되었습니다."
      echo "영향: 요청한 변경이 반영되지 않았습니다."
      echo "다음 액션: 승인 플래그와 사유를 넣고 재시도하세요."
      echo "  SAFE_EXEC_ALLOW_DANGEROUS=1"
      echo "  SAFE_EXEC_APPROVAL_NOTE=\"<승인사유>\""
      exit 2
    fi
  done
fi

if [ "${SAFE_EXEC_ALLOW_DANGEROUS:-0}" = "1" ] && [ -n "${SAFE_EXEC_APPROVAL_NOTE:-}" ]; then
  echo "[SAFE_EXEC] 위험 명령 승인 모드"
  echo "[SAFE_EXEC] 승인사유: $(sanitize_output "${SAFE_EXEC_APPROVAL_NOTE}")"
fi

set +e
RAW_OUTPUT=$("$@" 2>&1)
RC=$?
set -e

if [ "$RC" -eq 0 ]; then
  [ -n "$RAW_OUTPUT" ] && printf "%s\n" "$(sanitize_output "$RAW_OUTPUT")"
  exit 0
fi

echo "원인 요약: 명령 실행 중 오류가 발생했습니다."
echo "영향: 결과를 즉시 신뢰해 반영할 수 없습니다."
echo "다음 액션: 명령, 권한, 경로를 확인하고 재시도하세요."
exit "$RC"
