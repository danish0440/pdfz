#!/usr/bin/env bash
# Stage the PdfZ Nightly-only handoff for the Arch packager.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_tree="$1"
work="$2"
destination="$3"
basename="$4"
stage="$work/$basename"

mkdir -p "$work"
cp -R "$source_tree" "$stage"
mkdir "$stage/bin/.pdfz-nightly"
mv "$stage/bin/pdfz" "$stage/bin/.pdfz-nightly/pdfz"
cp "$here/nightly-arch-launch.sh" "$stage/bin/pdfz"
chmod 755 "$stage/bin/pdfz"
# Keep OCR models under share/pdfz-nightly so the Arch nightly package can install
# side-by-side with stable com.pintaz.pdfz without file conflicts on /usr/share/pdfz.
if [[ -d "$stage/share/pdfz" ]]; then
  mv "$stage/share/pdfz" "$stage/share/pdfz-nightly"
fi
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
