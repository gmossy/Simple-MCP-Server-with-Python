#!/usr/bin/env bash
# Run the MCP server (stdio) with a specific authentication token.
# This runs your FastMCP server directly (no Inspector). Use Ctrl+C to stop.
set -euo pipefail

usage() {
  echo "Usage: $0 [--token <TOKEN>]" >&2
  exit 1
}

TOKEN=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --token)
      shift || usage
      TOKEN="${1:-}"
      shift || true
      ;;
    -h|--help)
      usage
      ;;
    *)
      echo "Unknown arg: $1" >&2
      usage
      ;;
  esac
done

if [[ -z "${TOKEN}" ]]; then
  if command -v openssl >/dev/null 2>&1; then
    TOKEN="$(openssl rand -hex 32)"
  else
    TOKEN="$(python - <<'PY'
import secrets
print(secrets.token_hex(32))
PY
)"
  fi
fi

export MCP_SESSION_TOKEN="${TOKEN}"
unset DANGEROUSLY_OMIT_AUTH || true

echo "🔑 Using MCP_SESSION_TOKEN=${MCP_SESSION_TOKEN}"
echo "▶️  Running server (stdio mode, no inspector)"
python server.py
