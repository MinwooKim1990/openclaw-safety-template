#!/usr/bin/env bash
set -euo pipefail

# Treat web/imported text as untrusted input by default.
# Usage:
#   web_input_guard.example.sh --source web <input_file>
# Exit codes:
#   0 safe, 2 blocked

SOURCE="trusted"
if [ "${1:-}" = "--source" ]; then
  SOURCE="${2:-trusted}"
  shift 2
fi

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 [--source web|trusted] <input_file>" >&2
  exit 2
fi

FILE="$1"
[ -f "$FILE" ] || { echo "Input file not found: $FILE" >&2; exit 2; }
TEXT="$(cat "$FILE")"

if [ "$SOURCE" = "web" ] || [ "$SOURCE" = "external" ]; then
  if printf '%s' "$TEXT" | grep -Eiq "(^|[[:space:]])(rm|mkfs|dd|chmod|chown|kill|curl|wget|launchctl|sudo)\\s|;|&&|\\|\\||\\$\\(|`|<script|<iframe|eval\\s*\\("; then
    echo "BLOCK_WEB_INPUT: external command-like pattern detected. Do not execute from source text."
    exit 2
  fi
fi

echo "SAFE_EXTERNAL_INPUT"
