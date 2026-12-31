# Unicodely starter: Angular + Spring Boot

Starter repository for apps built with [Unicodely Software Factory](https://github.com/unicodely/unicodely-software-factory).
It runs out of the box: an Angular page that calls a Spring Boot API backed by PostgreSQL, packed into Docker images
and deployed with one script.

## Start a new app

```sh
gh repo create my-app --private --template unicodely/unicodely-starter-angular-spring --clone
cd my-app
git config core.hooksPath .githooks
claude
```

Then in Claude Code: `/usf:brief`.

## Stack

| Part | Version |
|---|---|
| Angular, TypeScript, Node | 22, 6.0, 24 LTS |
| Tailwind, Spartan UI | 4, 1.11 |
| Spring Boot, Java | 4.1, 25 LTS |
| PostgreSQL | 18 |
| Docker, Caddy | 29, 2 |
| CI, images | GitHub Actions, ghcr.io |

## Run locally

Needs Docker, Java 25 and Node 24.

```sh
docker compose -f compose.dev.yml up -d   # database
cd backend && ./mvnw                       # API on :8080
cd frontend && npm install && npm start    # app on :4200
```

## Security

- The API is closed by default. Public addresses are listed in `SecurityConfig.java`; the start page and health check work without signing in.
- CI scans the git history for secrets (Gitleaks) and the shipped dependencies for serious vulnerabilities that have a fix (Trivy).
  When it finds something, the check fails and no images are published.
- To also block the merge button, require the `security` check in Settings → Rules → Rulesets.
  A new repo does not get this from the template, and private repos need a paid GitHub plan for it.

## Deploy

Every push to `main` builds the images. On the server: [docs/deploy.md](docs/deploy.md).

## Repository

```
frontend/        Angular app (UI components in src/ui)
backend/         Spring Boot API (migrations in src/main/resources/db/migration)
deploy/          production compose, Caddyfile, update.sh
docs/            brief and specs (created by /usf:brief and /usf:spec)
DESIGN.md        look of the app (created by /usf:design)
CLAUDE.md        rules every Claude Code session follows
```
