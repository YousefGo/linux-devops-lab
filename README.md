# Savin Status

Uptime checker on Ubuntu VPS. Checks sites every 5 min and serves an HTML status page with nginx.

## Files
| File | Purpose |
|---|---|
| check.sh | checks sites.txt, writes logs/check.log and /var/www/status/index.html |
| backup.sh | daily tar.gz backup, keeps 7 days |
| verify.sh | 14 health checks for the whole server |
| config/ | copies of nginx, logrotate, fail2ban and sshd configs |

## Cron
- */5 * * * * check.sh
- 30 2 * * * backup.sh

## Security
ufw (22, 80 only), fail2ban on sshd, SSH key only, root login off.

## Verify
./verify.sh   # expect PASS=14 FAIL=0
