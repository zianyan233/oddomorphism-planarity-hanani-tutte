#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export SOURCE_DATE_EPOCH=1797292800 FORCE_SOURCE_DATE=1
for _ in 1 2; do
  pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$tmp" main.tex > "$tmp/pass.out" ||
    { cat "$tmp/pass.out"; exit 1; }
done
if grep -Eq 'Overfull|undefined references|undefined citations' "$tmp/main.log"; then
  grep -E 'Overfull|undefined references|undefined citations' "$tmp/main.log"
  exit 1
fi
cp "$tmp/main.pdf" main.pdf
grep 'Output written' "$tmp/pass.out" | sed -E 's@(/[^ ]+)/main\.pdf@main.pdf@'
