#!/usr/bin/env bash
# One-time server setup, run from your own machine:
#   script/setup_server.sh prepare   # before the first "cap production deploy"
#   script/setup_server.sh nginx     # after the first deploy
set -euo pipefail
cd "$(dirname "$0")/.."

DEPLOY=${DEPLOY:-deploy@deploy_server}
ADMIN=${ADMIN:-ubuntu@deploy_server} # needs passwordless sudo

case "${1:-}" in
prepare)
  # Keep the old (2025) app's key and database: cleanup removes its releases after a few deploys.
  ssh "$DEPLOY" 'bash -s' <<'REMOTE'
set -euo pipefail
cd /home/deploy/shopping
mkdir -p shared/config shared/storage
if [ ! -d backup-2025 ]; then
  mkdir -m 700 backup-2025.tmp
  for f in shared/config/master.key current/db/production.sqlite3; do
    [ ! -e "$f" ] || cp -p "$f" backup-2025.tmp/
  done
  mv backup-2025.tmp backup-2025
fi
REMOTE
  scp config/master.key "$DEPLOY:/home/deploy/shopping/shared/config/master.key"
  ssh "$DEPLOY" 'chmod 600 /home/deploy/shopping/shared/config/master.key'
  ;;
nginx)
  scp config/nginx/shopping.conf "$ADMIN:/tmp/shopping.nginx.conf"
  ssh "$ADMIN" 'bash -s' <<'REMOTE'
set -euo pipefail
DOMAIN=shopping.jedaeroweb.co.kr
AVAILABLE=/etc/nginx/sites-available/shopping
ENABLED=/etc/nginx/sites-enabled/shopping

# If nginx rejects the config, disable the site so the other sites can still reload.
reload() {
  sudo nginx -t || { sudo rm -f "$ENABLED"; echo "nginx config rejected, site disabled" >&2; exit 1; }
  sudo systemctl reload nginx
}

if ! sudo test -e "/etc/letsencrypt/live/$DOMAIN/fullchain.pem"; then
  # Temporary HTTP-only site to answer the ACME challenge.
  printf 'server {\n  listen 80;\n  server_name %s;\n  include snippets/letsencrypt.conf;\n}\n' "$DOMAIN" |
    sudo tee "$AVAILABLE" >/dev/null
  sudo ln -sfn "$AVAILABLE" "$ENABLED"
  reload
  sudo certbot certonly --webroot -w /var/www/letsencrypt -d "$DOMAIN" \
    --non-interactive --deploy-hook "systemctl reload nginx" </dev/null
fi

sudo install -m 644 /tmp/shopping.nginx.conf "$AVAILABLE"
rm -f /tmp/shopping.nginx.conf
sudo ln -sfn "$AVAILABLE" "$ENABLED"
reload
REMOTE
  ;;
*)
  echo "usage: $0 prepare|nginx" >&2
  exit 1
  ;;
esac
echo "Done."
