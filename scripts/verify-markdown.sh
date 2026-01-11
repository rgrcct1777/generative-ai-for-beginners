#!/usr/bin/env bash
# Simple helper script to reproduce the validate-markdown checks locally
set -euo pipefail

echo "Installing local linting tools..."
npm install -D markdownlint-cli markdown-link-check || true

echo "Running markdownlint..."
npx markdownlint "**/*.md"

echo "Running markdown-link-check on README.md (sample)..."
npx markdown-link-check README.md || true

echo "Checking for missing tracking ids in URLs (heuristic)..."
grep -Rho "https\?://[^)\"]\+" . | sort -u | grep -v "?wt.mc_id=" || true

echo "Checking relative links missing tracking (heuristic)..."
grep -R --line-number "\[.*\](\.\/.*)" | grep -v "?wt.mc_id=" || true

echo "All done. These checks approximate what the GitHub Action runs (see .github/workflows/validate-markdown.yml)."