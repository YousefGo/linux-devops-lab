#!/bin/bash
set -u
DIR=/home/deploy/savin-status
OUT=/var/www/status/index.html
LOG=$DIR/logs/check.log
NOW=$(date '+%F %T')
ROWS=""
DOWN=0
UP=0
while read -r url; do
  [ -z "$url" ] && continue
  read -r code secs <<< "$(curl -s -o /dev/null -m 10 -w '%{http_code} %{time_total}' "$url")"
  case "$code" in
    2*|3*) status="UP" UP=$((UP+1)) ;;
    000)   status="DOWN" DOWN=$((DOWN+1)) ;;
    *)     status="ERROR" ;;
  esac
  echo "$NOW $status $code ${secs}s $url" >> "$LOG"
  ROWS="$ROWS<tr><td>$url</td><td>$status</td><td>$code</td><td>${secs}s</td></tr>"
done < "$DIR/sites.txt"

cat > "$OUT.tmp" <<HTML
<h1>Savin Status</h1>
<p>Last check: $NOW</p>
<p>UP: $UP | DOWN: $DOWN</p>
<table border="1" cellpadding="6">
<tr><th>Site</th><th>Status</th><th>Code</th><th>Time</th></tr>
$ROWS
</table>
HTML
mv "$OUT.tmp" "$OUT"
