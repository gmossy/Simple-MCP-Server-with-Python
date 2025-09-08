#!/usr/bin/env bash
# Run the MCP client with authentication. If no token is provided, a random one is generated.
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
  # Generate a random token if not provided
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
echo "▶️  Running client (this will spawn the server as a child via stdio)"
python client.py
