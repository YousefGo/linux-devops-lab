#!/bin/bash
set -euo pipefail
BK=/home/deploy/backups
FILE="$BK/savin-$(date +%F).tar.gz"
mkdir -p "$BK"
crontab -l > /home/deploy/savin-status/crontab.bak
tar -czf "$FILE" -C / \
  home/deploy/savin-status \
  var/www/status \
  etc/nginx/sites-available/status \
  etc/logrotate.d/savin-status \
  etc/fail2ban/jail.local \
  etc/ssh/sshd_config.d/00-hardening.conf
find "$BK" -name 'savin-*.tar.gz' -mtime +7 -delete
echo "$(date '+%F %T') OK $FILE $(du -h "$FILE" | cut -f1)"
