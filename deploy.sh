#!/usr/bin/env bash
set -euo pipefail

# Deploy static files to GitHub Pages via gh-pages branch
echo "Deploying to GitHub Pages..."

# Ensure we're in a git repository
if ! git rev-parse --is-inside-work-tree &>/dev/null; then
  echo "Error: Not inside a git repository." >&2
  exit 1
fi

# Ensure the remote 'origin' exists
if ! git remote get-url origin &>/dev/null; then
  echo "Error: No 'origin' remote found. Add one with: git remote add origin <url>" >&2
  exit 1
fi

# Push current directory to gh-pages branch
git subtree push --prefix . origin gh-pages

# Derive GitHub Pages URL from remote
REMOTE_URL=$(git remote get-url origin)
# Convert SSH remote (git@github.com:user/repo.git) to HTTPS Pages URL
if [[ "$REMOTE_URL" =~ git@github\.com:(.+/.+)\.git ]]; then
  SLUG="${BASH_REMATCH[1]}"
elif [[ "$REMOTE_URL" =~ https://github\.com/(.+/.+)\.git ]]; then
  SLUG="${BASH_REMATCH[1]}"
elif [[ "$REMOTE_URL" =~ https://github\.com/(.+/.+) ]]; then
  SLUG="${REMOTE_URL#https://github.com/}"
fi

OWNER=$(echo "$SLUG" | cut -d'/' -f1)
REPO=$(echo "$SLUG" | cut -d'/' -f2)
PAGES_URL="https://${OWNER}.github.io/${REPO}/"

echo ""
echo "✅ Deployed successfully!"
echo "🌐 GitHub Pages URL: $PAGES_URL"
echo ""
echo "Note: It may take a few minutes for changes to appear."
