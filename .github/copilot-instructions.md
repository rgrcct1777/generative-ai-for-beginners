# GitHub Copilot / AI agent instructions for contributors

Purpose: Short, actionable guidance to help AI coding agents be productive immediately in this repo.

## Quick snapshot ✅
- This repository is a 21-lesson **course** (curriculum) with lessons in Markdown + runnable **Python** and **TypeScript** samples (often as notebooks and small apps).
- Primary model providers used: **Azure OpenAI**, **OpenAI**, **Hugging Face**. Many examples expect local env vars (see `.env.copy`).

## Where to start (commands & files) 🔧
- Local env template: `./.env.copy` (copy to `.env` and fill API keys). Many TypeScript samples include `*.env-sample` next to the app.
- Generate PDF of docs: run `npm install` then `npm run convert` (uses `docsify-to-pdf`; see `docsifytopdf.js`).
- CI checks you must satisfy: `.github/workflows/validate-markdown.yml` runs markdown checks (broken paths, tracking, locale). Fix issues before or in your PR.

## Environment variables to expect (examples) 🧾
- OpenAI: `OPENAI_API_KEY`
- Azure OpenAI: `AZURE_OPENAI_API_KEY`, `AZURE_OPENAI_ENDPOINT`, `AZURE_OPENAI_DEPLOYMENT`, `AZURE_OPENAI_EMBEDDINGS_DEPLOYMENT`, `AZURE_OPENAI_API_VERSION`
- Do NOT commit secrets; use `.env` locally and GitHub Secrets for workflows (see `co-op-translator.yml` for an example of secrets usage).

## Repo-specific rules (must follow) ⚠️
- Links MUST include tracking query params (e.g. `?wt.mc_id=`) for both external URLs and relative links per `CONTRIBUTING.md`. Relative links should start with `./` or `../`.
- Images must be placed in the containing lesson's `./images` folder and use English characters/dashes.
- Translations are automated via Co-op Translator (`.github/workflows/co-op-translator.yml`) — **do not use machine translation** when contributing manual translations (see `CONTRIBUTING.md`).
- Use separate PRs for translations vs code/documentation changes.

## Key code patterns & canonical examples 📌
- Azure OpenAI (TypeScript): use `@azure/openai` with `OpenAIClient` and `AzureKeyCredential` (example: `11-integrating-with-function-calling/typescript/function-app/src/main.ts`). Run it locally via:
  - cd `11-integrating-with-function-calling/typescript/function-app`
  - `npm install` then `cp .env-sample .env` and `npm start` (nodemon runs `npx ts-node ./src/main.ts`).
- Text generation (TypeScript): see `06-text-generation-apps/typescript/recipe-app` (has `.env-sample` and `package.json` with `start` script).
- Chat completions (TypeScript): see `07-building-chat-applications/typescript/chat-completions-app` — copy `.env-sample` and `npm start` to smoke-test.
- Image generation (TypeScript): `09-building-image-applications/typescript/image-generation-app` follows the same pattern (install, copy `.env-sample`, `npm start`).
- Python Azure OpenAI/openai usage (notebooks): set `openai.api_base` and `openai.api_key` or `AzureOpenAI(..., api_key=os.environ['AZURE_OPENAI_API_KEY'])` (examples: `11/.../python/aoai-assignment.ipynb`, `15-rag-and-vector-databases/notebook-rag-vector-databases.ipynb`). Smoke-test notebooks by executing them with Jupyter (see Local validation below).
- Function-calling flow (pattern used throughout): 1) include `functions` schema in the chat request, 2) detect `function_call` in model response, 3) call local function and append a `role:function` message with function results, 4) call chat completions again to generate the final response (see `11/README.md` and `11/typescript/function-app/src/main.ts`).
- Embeddings / RAG: `15-rag-and-vector-databases/notebook-rag-vector-databases.ipynb` uses `AZURE_OPENAI_EMBEDDINGS_DEPLOYMENT` and includes evaluation cells — run the notebook to validate end-to-end behavior.
- Docs build: `docsifytopdf.js` controls `npm run convert` → generates `pdf/readme.pdf`.

## Editing docs & examples (practical checklist) ✅
- When editing lesson README or notebooks:
  - Ensure all relative links are valid and include `?wt.mc_id=` (the repo's `validate-markdown` workflow enforces this).
  - Add/update images in the local `images/` folder; image names must use English characters and dashes.
  - For code changes: prefer to update both language samples (Python and TypeScript) when applicable; prefer small, focused PRs.

### Local validation — quick commands (run before opening a PR) 🔧
Run these commands from the repository root to catch common issues locally:

- Install Node deps (repo-level and per-sample):
  - `npm ci` (at repo root)
  - For a sample (example):
    - `cd 11-integrating-with-function-calling/typescript/function-app`
    - `npm install`
    - `cp .env-sample .env` (fill env vars)
    - `npm start` (smoke test)

- Build / convert docs (optional):
  - `npm run convert` (generates `pdf/readme.pdf` using `docsify-to-pdf`)

- Markdown checks & link validation:
  - Install linters: `npm install -D markdownlint-cli markdown-link-check`
  - Run markdown linter: `npx markdownlint "**/*.md"`
  - Run link checker on a single file: `npx markdown-link-check README.md`
  - Quick grep for URLs missing tracking (basic heuristic):
    - `grep -Rho "https\?://[^)\"]\+" . | sort -u | grep -v "?wt.mc_id=" || true`

- Notebook smoke-tests (Python):
  - Create/activate venv: `python -m venv .venv && source .venv/bin/activate`
  - `python -m pip install -U pip`
  - `python -m pip install -r requirements.txt`
  - Execute a notebook (example):
    - `jupyter nbconvert --to notebook --execute 11-integrating-with-function-calling/python/aoai-assignment.ipynb --output executed-aoai.ipynb --ExecutePreprocessor.timeout=600`

- Grep checks for relative links without tracking (heuristic):
  - `grep -R --line-number "\[.*\](\.\/.*)" | grep -v "?wt.mc_id=" || true`

- Additional quick tests:
  - Run `npx markdownlint` and `npx markdown-link-check` in files you changed.
  - For TypeScript samples, run their `npm install` and `npm start` to do a smoke test.

> Note: These commands are practical heuristics to catch issues locally; the repository uses GitHub Actions (`.github/workflows/validate-markdown.yml`) for the authoritative checks on PRs.

- For translations: avoid editing `translations/` directly unless instructed; prefer to change the source language and let the Co-op Translator workflow generate translations.

## Reproduce CI checks locally (quick) 🔁
- Use the Makefile targets from repo root:
  - `make install` — install repo-level Node deps
  - `make lint-md` — run `markdownlint` across all `*.md` files
  - `make link-check` — run `markdown-link-check` on `README.md` (adjust as needed)
  - `make docs` — run `npm run convert` to build `pdf/readme.pdf`
  - `make notebook-test` — creates a venv, installs Python deps and executes the example notebook
  - `make verify` — run markdown lint + link-check
- Or run the helper script directly: `./scripts/verify-markdown.sh` (make executable: `chmod +x ./scripts/verify-markdown.sh`).

Optional: run GitHub Actions locally using `nektos/act` (may need setup):
- `act -j check-broken-paths` (requires Docker and event emulation). See https://github.com/nektos/act for details.

> Note: The authoritative checks run in CI via `.github/workflows/validate-markdown.yml`. These local steps are *approximations* to help catch issues before opening a PR.

## CI & validation notes 🧪
- `validate-markdown.yml` runs on PRs touching `*.md` and `*.ipynb` (ignores `translations/` and `translated_images/`). Fix broken links or missing tracking before requesting review.
- Co-op Translator opens PRs with updated translated content. If your change should be translated, it will be handled by that workflow.

## When to open an issue or a PR 📝
- Open an issue if you'd like to change cross-cutting rules (tracking IDs, translation policy, validation behavior) or need a maintainer decision.
- For doc/code fixes: open a small, focused PR; follow `CONTRIBUTING.md` (separate PRs for translations vs code docs, include tracking in links).

## Quick search queries for the codebase 🔎
- `AZURE_OPENAI` — find all Azure AOAI usage
- `.env.copy` — see templates for required env variables
- `docsify` / `docsify-to-pdf` — docs build tooling
- `john0isaac/action-check-markdown` or `validate-markdown.yml` — CI validations
- `co-op-translator.yml` or `translate -l` — translation automation

---
If anything is missing or any example needs to be more specific (which files or lessons you'd like me to reference), tell me which parts to expand and I'll update this file. 🙌
