#!/usr/bin/env bash
set -euo pipefail

# Public redaction utility (template)
# Usage:
#   public_publish_guard.example.sh <input_file> > cleaned.txt

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <input_file>" >&2
  exit 2
fi

INPUT="$1"
[ -f "$INPUT" ] || { echo "Input file not found: $INPUT" >&2; exit 2; }

python3 - "$INPUT" <<'PY'
import re, sys
from pathlib import Path
text = Path(sys.argv[1]).read_text(errors='ignore')
patterns = [
    (r"\b(?:gho|ghp|ghu)_[A-Za-z0-9_]{20,}\b", "[GH_TOKEN_REDACTED]"),
    (r"\bsk-[a-zA-Z0-9]{20,}\b", "[OPENAI_KEY_REDACTED]"),
    (r"\bxox[baprs]-[A-Za-z0-9-]{10,}\b", "[SLACK_TOKEN_REDACTED]"),
    (r"\bAKIA[0-9A-Z]{16}\b", "[AWS_KEY_REDACTED]"),
    (r"\b(?:token|password|apikey|api_key|secret)\s*[:=]\s*['\"]?[^'\"\s]+['\"]?", "[REDACTED_SECRET]"),
]
for p, r in patterns:
    text = re.sub(p, r, text)
print(text)
PY
