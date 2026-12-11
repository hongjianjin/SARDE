#!/usr/bin/env bash
# Start the Shiny app and check that it serves its page. Run from the project root:
#   bash tests/smoke_app.sh
set -u
PORT=${PORT:-3838}
Rscript -e "shiny::runApp('.', port = $PORT, host = '127.0.0.1', launch.browser = FALSE)" > app.log 2>&1 &
PID=$!
ok=0
for i in $(seq 1 90); do                       # wait up to ~3 min for start-up
  if ! kill -0 "$PID" 2>/dev/null; then echo "App process exited early:"; cat app.log; exit 1; fi
  if curl -fs "http://127.0.0.1:$PORT/" -o page.html 2>/dev/null; then ok=1; break; fi
  sleep 2
done
kill "$PID" 2>/dev/null
if [ "$ok" != 1 ]; then echo "App did not respond:"; cat app.log; exit 1; fi
grep -q "SARDE" page.html && echo "smoke_app: OK (page served, contains SARDE)" || { echo "Page served but SARDE not found"; head -c 800 page.html; exit 1; }
