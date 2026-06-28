# Copilot / AI agent instructions

Purpose
- Help AI coding assistants quickly become productive in this repository by describing where to look, project-specific conventions, and typical developer workflows.

Quick start (what to inspect first)
- Open the repository root and inspect these files (if present): `README.md`, `CONTRIBUTING.md`, `package.json`, `pyproject.toml`, `requirements.txt`, `Makefile`, `Dockerfile`, `.github/workflows/`, `src/`, `tests/`, `openapi.yaml`.
- If `package.json` exists, prefer `npm run` / `yarn` scripts listed there. If `pyproject.toml` or `requirements.txt` exist, prefer `python -m pip install -r requirements.txt` or `pipx` commands found in docs.

Architecture discovery checklist
- Identify top-level services or folders: common names include `api/`, `web/`, `worker/`, `packages/`, `services/`. Treat each as a separate service boundary.
- Look for `Dockerfile`, `docker-compose.yml`, or `.github/workflows/` for how services are built and run in CI.
- Search for `openapi.yaml`, `schema/`, or `proto/` to find API contracts and data flow between components.

Developer workflows (how to build, test, debug)
- Always prefer repository-provided scripts: `package.json` scripts, `Makefile` targets, or `scripts/` folder. Run the script named `test`, `lint`, or `start` first if present.
- If no scripts exist, infer commands from language files: for Node.js check `node -v` and run `npm test`; for Python, run `python -m pytest`.
- Check `.github/workflows/` for CI steps — they document exact build and test commands used in CI.

Project-specific conventions to look for
- Monorepo indicators: `packages/`, `workspaces` in `package.json`, or `pnpm-workspace.yaml` — operate per-package unless told to change global behavior.
- Configuration location: check for `config/`, `settings/`, `.env`, or `env.example`. Prefer reading these before changing code that uses env vars.
- Linting/formatting: look for `.eslintrc`, `.prettierrc`, `pyproject.toml` sections for `black`/`flake8`. Follow those rules when generating or modifying code.

Integration points and external dependencies
- Inspect `docker-compose.yml`, `infra/`, `terraform/`, or `helm/` folders for external services (databases, queues, caches) and required environment variables.
- If `requirements.txt`/`package.json` lists cloud SDKs (aws-sdk, azure), assume cloud integration and avoid making breaking changes without checking infra code.

Patterns and examples (how to reference code)
- When referring to files in suggestions, point to specific paths (e.g., `src/main.py`, `api/routes/user.js`) and prefer editing small, targeted files over broad refactors.
- If adding tests, mirror existing test organization under `tests/` and use the same test runner (pytest, jest) as the repo's CI.

Merging and editing guidance
- If a `.github/copilot-instructions.md` or `AGENT.md` already exists, merge preserving any project-specific examples and commands. Do not overwrite without keeping prior content.
- Keep changes minimal, focused, and consistent with existing code style. Run repository test/lint commands before proposing large changes.

When in doubt
- Ask for the repository's README or maintainers' guidance if available. If a requested task needs credentials or external services, explain the missing pieces and propose a safe, testable alternative.

Feedback
- After making changes, prompt the user: "Are any of these commands or paths incorrect for this repo?" and iterate.
