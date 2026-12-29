#!/bin/sh
# Prints the built resume page to files/Jack-Howard-Resume.pdf.
set -e
profile="$(mktemp -d)"
out="$PWD/files/Jack-Howard-Resume.pdf"
rm -f "$out"
mkdir -p files

"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --user-data-dir="$profile" --no-first-run \
  --no-pdf-header-footer --print-to-pdf="$out" \
  "file://$PWD/_site/resume/index.html" >/dev/null 2>&1 &
chrome=$!

# Chrome can stay open after printing, so wait for the file and then close it.
tries=0
while [ ! -s "$out" ] && [ "$tries" -lt 30 ]; do
  sleep 1
  tries=$((tries + 1))
done
sleep 1
kill "$chrome" 2>/dev/null || true
wait "$chrome" 2>/dev/null || true
rm -rf "$profile" || true
[ -s "$out" ] && echo "Wrote $out"
