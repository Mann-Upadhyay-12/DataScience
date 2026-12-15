#!/usr/bin/env bash
# Open Texas Grid Battery Dispatch Dashboard
#   ./open_dashboard.sh        -> demo.html  (presentation view: ML evidence only)
#   ./open_dashboard.sh full   -> index.html (full dashboard, for Q&A)

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT=8000
# Find an available port starting from 8000
while ! python3 -c "import socket, sys; s = socket.socket(); s.bind(('', int(sys.argv[1]))); s.close()" "$PORT" 2>/dev/null; do
    PORT=$((PORT + 1))
done

PAGE="demo.html"
[ "${1:-}" = "full" ] && PAGE="index.html"

URL="http://localhost:${PORT}/${PAGE}"

# If Python 3 is available, spin up a local HTTP server and open the browser
if command -v python3 >/dev/null 2>&1; then
    echo "Starting local dashboard server on http://localhost:${PORT}..."
    cd "$DIR" || exit 1
    python3 -m http.server "$PORT" &
    SERVER_PID=$!

    # Wait briefly for server to bind
    sleep 0.5

    # Open dashboard in default browser
    if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$URL" >/dev/null 2>&1 &
    elif command -v open >/dev/null 2>&1; then
        open "$URL" >/dev/null 2>&1 &
    fi

    echo "Dashboard opened at $URL"
    echo "Press Ctrl+C to stop the server."

    trap "kill $SERVER_PID 2>/dev/null; exit 0" INT TERM
    wait "$SERVER_PID"
else
    # Fallback: direct browser open via file URI
    if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$DIR/$PAGE" >/dev/null 2>&1 &
    elif command -v open >/dev/null 2>&1; then
        open "$DIR/$PAGE" >/dev/null 2>&1 &
    fi
fi
