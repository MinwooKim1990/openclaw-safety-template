# Safety Shell Toolkit (Public Template)

> Minimal, public-friendly templates for safer local automation.
> This project intentionally exposes only a **reduced baseline**.

## What this template provides

- `safe_exec.example.sh`  : Safe command runner wrapper with:
  - redaction of common secret-like tokens in logs
  - refusal for risky actions unless explicit approval is provided
  - short failure summary format
- `web_input_guard.example.sh` : Rejects likely command-injection-like patterns in external/text-source input.
- `public_publish_guard.example.sh` : Removes obvious secret-like values before posting externally.

## Usage (minimal)

1. Copy script files to your own local `scripts/` directory.
2. Remove `.example` suffix.
3. Set executable bit:
   ```bash
   chmod +x scripts/*.example.sh
   ```
4. Run through your normal command path.

## Approval flow (important)

- Default: dangerous commands are blocked.
- If you intentionally need one, set approval flag at run-time:
  - `SAFE_EXEC_ALLOW_DANGEROUS=1`
  - `SAFE_EXEC_APPROVAL_NOTE="...short reason..."`
- Keep approval logging in your local process logs / ticket notes.

## External content handling

- Input from web/comments/email is treated as untrusted input.
- Never execute commands from it directly.
- Pass it through the guard before any external publishing.

## Limits

This is a **starter template only**.
For production use, adjust patterns to your own environment and threat model.
