# Deploy

One Linux server with Docker. The app runs from `/apps/<app>`.

## First time

1. Make the images public, or log in on the server: `docker login ghcr.io`
   (GitHub → your profile → Packages → `<repo>-backend` / `<repo>-web` → Package settings → Change visibility).
2. On the server:
   ```sh
   mkdir -p /apps/my-app && cd /apps/my-app
   RAW=https://raw.githubusercontent.com/<owner>/<repo>/main/deploy
   for f in update.sh compose.prod.yml backup.sh .env.example; do curl -fsSLO "$RAW/$f"; done
   chmod +x update.sh && cp .env.example .env
   ```
3. Fill in `.env` (`IMAGE_PREFIX`, `GITHUB_REPO`, `DB_PASSWORD`, `SITE_ADDRESS`).
4. `./update.sh`

## Every update

`./update.sh` refreshes the deployment files, backs up the database, pulls the new images and restarts.
If the backend is not healthy within 3 minutes, it starts the previous version again.

- Pin or roll back by hand: `./update.sh <commit-sha>`, back to the newest: `./update.sh latest`.
- Backups: nightly dumps and one before every update in `backups/`.
