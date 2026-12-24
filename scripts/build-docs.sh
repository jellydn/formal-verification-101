#!/usr/bin/env bash
# Copy the notes into the MkDocs source folder, then build the site.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf .docs
mkdir .docs
cp README.md .docs/index.md
cp -R notes log .docs/
mkdocs build "$@"
