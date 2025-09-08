#!/usr/bin/env bash

set -euo pipefail

# Ensure authentication is enabled (do not bypass auth in dev by accident)
unset DANGEROUSLY_OMIT_AUTH || true

# Free Inspector/proxy ports if they are already in use
if lsof -ti:6274 >/dev/null 2>&1; then
  lsof -ti:6274 | xargs kill -9 || true
fi
if lsof -ti:6277 >/dev/null 2>&1; then
  lsof -ti:6277 | xargs kill -9 || true
fi

echo "Starting MCP Inspector (mcp dev server.py) with authentication..."
echo "Tip: The Inspector token is different from MCP_SESSION_TOKEN. We'll auto-open the URL with the token."

# Run mcp dev and auto-open the Inspector when the session token appears.
# If stdbuf is available (GNU coreutils), use it for line-buffered output; otherwise, run directly.
MCPCMD=(mcp dev server.py)
if command -v stdbuf >/dev/null 2>&1; then
  MCPCMD=(stdbuf -oL -eL mcp dev server.py)
fi

"${MCPCMD[@]}" \
  | tee >(awk '
      /Session token:/ {
        token=$NF;
        printf "\n🔑 Session token: %s\n", token > "/dev/stderr";
        cmd=sprintf("open \"http://localhost:6274?token=%s\"", token);
        system(cmd);
      }
    ')

# Note: This script runs the dev server once and streams logs. Use Ctrl+C to stop.
