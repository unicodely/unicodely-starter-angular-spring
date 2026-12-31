# Project rules

This app is built with [Unicodely Software Factory](https://github.com/unicodely/unicodely-software-factory).
Flow: `/usf:brief` → `/usf:design` → [`/usf:spec` → `/usf:build` → `/usf:deploy`] ↺

## Source of truth
- What to build: `docs/brief.md`. How it looks: `DESIGN.md` (created by /usf:design). Current work: the newest spec in `docs/specs/` and its GitHub issues.
- Build only what the brief and the current spec ask for. Anything else: ask first.
- When a request conflicts with the brief, say so and ask. Never change the brief silently.

## Stack (fixed, do not swap or add frameworks)
- Frontend `frontend/`: Angular 22 (standalone, signals, zoneless), Tailwind 4, Spartan UI.
  UI components live in `frontend/src/ui` (alias `@ui/*`); add new ones with
  `npx ng g @spartan-ng/cli:ui --name=<component>`. Use design tokens from `src/styles.css`, no hard-coded colors.
- Backend `backend/`: Spring Boot 4.1, Java 25, Spring Data JPA, Flyway, PostgreSQL 18.
  One module, packages per feature. The base package `com.example.app` (and `groupId`/`artifactId` in `pom.xml`)
  is a placeholder: rename it to the app's own package before the first feature, in one commit.
  Flyway owns the schema: new change = new file `V<n>__<what>.sql`,
  never edit an applied migration. REST under `/api`.
- Runtime: Docker Compose, Caddy (`deploy/`). Images are built by GitHub Actions and published to ghcr.io.
- New dependency only when the task cannot be done reasonably without it. Say why.

## How to work
- Small steps. Tests first, then code. Never change a test just to make it pass.
- After each task run the build and tests: `cd backend && ./mvnw verify`, `cd frontend && npx ng build && npx ng test --watch=false`.
- Simple over clever: no premature abstractions, no unused code, no code "for later".
- Everything in the repo (code, comments, docs, commits, PRs) is in English.

## Security
- Every API address needs a signed-in user unless `backend/.../security/SecurityConfig.java` lists it as public.
  Make an address public only when the brief or the spec says so. If the brief says sign-in "none", list the app's addresses there.
- Never turn off the login requirement or CSRF to make something work.
- Secrets never go into the repo, not even in tests. A secret that was committed is leaked: replace it, deleting it is not enough.
- CI job `security` red = do not merge. Update the dependency; accept a vulnerability in `.trivyignore` only with the user's OK.

## Git
- Conventional Commits: `<type>(<scope>): <subject>`, types feat fix docs style refactor perf test build ci chore revert,
  first line up to 100 characters. Checked by `.githooks/commit-msg` and CI.
- `main` = production, `develop` = integration. One branch per spec and one PR per stage; the PR closes that stage's issues.

## Run locally
- Database: `docker compose -f compose.dev.yml up -d` (Postgres on port 5433)
- Backend: `cd backend && ./mvnw` (http://localhost:8080)
- Frontend: `cd frontend && npm install && npm start` (http://localhost:4200, proxies `/api` to the backend)
