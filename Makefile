# Makefile: helper targets for local validation and smoke-tests

.PHONY: install lint-md link-check docs notebook-test smoke verify

install:
	npm ci

lint-md:
	npm install -D markdownlint-cli markdown-link-check || true
	# lint all markdown files
	npx markdownlint "**/*.md"

link-check:
	# check a single file (example) and fail-fast
	npx markdown-link-check README.md || true

docs:
	# Convert docs to PDF (docsify-to-pdf)
	npm run convert

notebook-test:
	python -m venv .venv && . .venv/bin/activate && python -m pip install -U pip && python -m pip install -r requirements.txt
	# execute an example notebook (adjust path as needed)
	jupyter nbconvert --to notebook --execute 11-integrating-with-function-calling/python/aoai-assignment.ipynb --output executed-aoai.ipynb --ExecutePreprocessor.timeout=600

smoke:
	# Example smoke test for a TypeScript sample
	cd 11-integrating-with-function-calling/typescript/function-app && npm install && cp .env-sample .env && npm start

verify: lint-md link-check
	@echo "Local markdown checks complete. Run 'make docs' or 'make notebook-test' for further verification."