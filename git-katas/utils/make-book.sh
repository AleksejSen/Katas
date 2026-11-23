#!/usr/bin/env bash
# Build the Git Kata Book (PDF): the Git guide (LEARN.md), every kata with
# its Learn part and task, and the walkthroughs as an appendix.
#
# Usage: utils/make-book.sh [output.pdf]      (default: Git_Kata_Book.pdf)
# Needs: python3, pandoc, weasyprint
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
OUT=$(realpath -m "${1:-$ROOT/Git_Kata_Book.pdf}")
BOOK=$ROOT/utils/book

for tool in python3 pandoc weasyprint; do
    command -v "$tool" >/dev/null || { echo "make-book: $tool is not installed" >&2; exit 1; }
done

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

python3 "$BOOK/build_book.py" "$ROOT" "$TMP/book.md"
cp "$BOOK/book.css" "$TMP/"
pandoc "$TMP/book.md" -f gfm-raw_html -t html5 -s --toc --toc-depth=2 \
    --metadata title="Git Kata Book" \
    --metadata subtitle="A learning guide with hands-on exercises" \
    --metadata date="$(date +%Y-%m-%d)" \
    --metadata lang=en \
    -c book.css -o "$TMP/book.html"
python3 "$BOOK/build_book.py" --fix-toc "$TMP/book.html"
weasyprint "$TMP/book.html" "$OUT" 2> >(grep -v -e '^WARNING: Ignored' -e 'is not supported' >&2)
echo "Book written to $OUT ($(pdfinfo "$OUT" 2>/dev/null | awk '/^Pages/ {print $2 " pages"}'))"
