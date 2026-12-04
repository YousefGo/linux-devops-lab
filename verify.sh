#!/bin/bash
PASS=0; FAIL=0
ok(){ echo "✅ $1"; PASS=$((PASS+1)); }
bad(){ echo "❌ $1"; FAIL=$((FAIL+1)); }

systemctl is-active --quiet nginx                                  && ok "nginx running"          || bad "nginx running"
[ "$(curl -s -o /dev/null -w '%{http_code}' localhost)" = 200 ]    && ok "site returns 200"       || bad "site returns 200"
grep -q 'index index.html;' /etc/nginx/sites-available/status      && ok "nginx index line"       || bad "nginx index line"
[ "$(stat -c %a /var/www/status)" = 755 ]                          && ok "web dir is 755"         || bad "web dir is 755"
sudo ufw status | grep -q '80/tcp.*ALLOW'                          && ok "ufw allows 80"          || bad "ufw allows 80"
sudo ufw status | grep -q 'OpenSSH.*ALLOW'                         && ok "ufw allows SSH"         || bad "ufw allows SSH"
systemctl is-active --quiet fail2ban                               && ok "fail2ban running"       || bad "fail2ban running"
sudo sshd -T | grep -q '^passwordauthentication no'                && ok "SSH password off"       || bad "SSH password off"
sudo sshd -T | grep -q '^permitrootlogin no'                       && ok "SSH root login off"     || bad "SSH root login off"
swapon --show | grep -q swapfile                                   && ok "swap on"                || bad "swap on"
[ "$(crontab -l | grep -c '^[^#]')" -eq 2 ]                        && ok "2 cron jobs"            || bad "2 cron jobs"
[ -n "$(find ~/savin-status/logs/check.log -mmin -6)" ]            && ok "check ran < 6 min ago"  || bad "check ran < 6 min ago"
[ -n "$(find ~/backups -name 'savin-*.tar.gz' -mtime -1)" ]        && ok "backup < 1 day old"     || bad "backup < 1 day old"
[ -f /etc/logrotate.d/savin-status ]                               && ok "logrotate config"       || bad "logrotate config"

echo "---- PASS=$PASS FAIL=$FAIL"
[ $FAIL -eq 0 ]
