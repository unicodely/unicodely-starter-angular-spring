#!/bin/sh
# Updates the app on the server (run it in the app directory, next to .env):
#   ./update.sh               newest version (images tagged "latest")
#   ./update.sh <commit-sha>  that version (pin / manual rollback); stored as TAG in .env
#   ./update.sh latest        back to the newest version after a pin
#
# Steps: refresh the deployment files from GitHub (main), back up the database, pull the images, restart,
# wait until the backend is healthy. If it is not healthy in 3 minutes, the previous images are started again.
# .env is never touched except for TAG.
set -eu
cd "$(dirname "$0")"

say() { printf '\n==> %s\n' "$*"; }
fail() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

[ -f .env ] || fail ".env is missing in $(pwd) (copy .env.example and fill it in)"
env_value() { sed -n "s/^$1=//p" .env | tail -n 1; }
COMPOSE="docker compose -f compose.prod.yml"

# 1. version
if [ $# -ge 1 ]; then
  case "$1" in
    latest | [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]*) ;;
    *) fail "version must be 'latest' or a commit SHA, got: $1" ;;
  esac
  if grep -q '^TAG=' .env; then sed -i "s/^TAG=.*/TAG=$1/" .env; else printf 'TAG=%s\n' "$1" >> .env; fi
fi
TAG=$(env_value TAG); TAG=${TAG:-latest}
say "Version: $TAG"

# 2. deployment files (a changed update.sh restarts itself)
REPO=$(env_value GITHUB_REPO)
if [ -n "$REPO" ]; then
  say "Deployment files"
  RAW="https://raw.githubusercontent.com/$REPO/main/deploy"
  for f in update.sh compose.prod.yml backup.sh; do
    curl -fsSL "$RAW/$f" -o "$f.new" || { rm -f "$f.new"; fail "download of $f failed"; }
    if [ -f "$f" ] && cmp -s "$f" "$f.new"; then
      rm "$f.new"; echo "  $f unchanged"
    else
      mv "$f.new" "$f"; echo "  $f updated"
      if [ "$f" = update.sh ]; then chmod +x update.sh; echo "  restarting the new update.sh"; exec ./update.sh; fi
    fi
  done
fi

# 3. remember the running images (for the automatic rollback) and back up the database
PREFIX=$(env_value IMAGE_PREFIX)
ROLLBACK=no
if $COMPOSE ps --status running --services 2>/dev/null | grep -qx backend; then
  for s in backend web; do
    c=$($COMPOSE ps -q $s)
    docker tag "$(docker inspect -f '{{.Image}}' "$c")" "$PREFIX-$s:rollback" 2>/dev/null \
      || docker tag "$(docker inspect -f '{{.Config.Image}}' "$c")" "$PREFIX-$s:rollback"
  done
  ROLLBACK=yes
fi
if $COMPOSE ps --status running --services 2>/dev/null | grep -qx db; then
  say "Database backup"
  mkdir -p backups
  file="backups/before-update-$(date -u +%Y-%m-%d-%H%M).sql.gz"
  $COMPOSE exec -T db pg_dump -U app --no-owner app | gzip > "$file.tmp" || { rm -f "$file.tmp"; fail "backup failed, nothing was changed"; }
  mv "$file.tmp" "$file"
  echo "  $file ($(du -h "$file" | cut -f1))"
  find backups -name 'before-update-*.sql.gz' -mtime +30 -delete
fi

# 4. images and restart
say "Pulling images"
$COMPOSE pull
say "Restarting"
# "up" fails when the backend never gets healthy; the check below decides what happens then
$COMPOSE up -d --remove-orphans || true

# 5. wait for the backend (database migrations run at its start)
wait_healthy() {
  i=0
  while :; do
    status=$(docker inspect -f '{{.State.Health.Status}}' "$($COMPOSE ps -q backend)" 2>/dev/null || echo unknown)
    [ "$status" = healthy ] && return 0
    i=$((i + 1)); [ "$i" -gt 60 ] && return 1
    sleep 3
  done
}
say "Waiting for the backend"
if wait_healthy; then
  echo "  backend healthy"
else
  $COMPOSE logs --tail 60 backend
  [ "$ROLLBACK" = yes ] || fail "backend is not healthy after 3 minutes and there is no previous version to go back to"
  say "Backend not healthy after 3 minutes: starting the previous version"
  TAG=rollback $COMPOSE up -d --remove-orphans || true
  wait_healthy || fail "the previous version is not healthy either. Database backup: backups/"
  fail "update rolled back, the previous version is running. If the new version changed the database, restore it from backups/"
fi

# 6. clean up
docker image prune -f > /dev/null
say "Done"
$COMPOSE ps --format 'table {{.Service}}\t{{.Status}}'
