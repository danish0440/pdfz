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
# The file managers' "Combine files in PdfZ" entries (#585) sit at paths the stable package
# owns and run the stable `pdfz` command: leave them out of Nightly, as the deb/rpm do.
rm -rf "$stage/share/kio/servicemenus" "$stage/share/nemo/actions" \
  "$stage/share/file-manager/actions" "$stage/share/pdfz/nautilus-scripts"
rmdir -p --ignore-fail-on-non-empty "$stage/share/kio" "$stage/share/nemo" "$stage/share/file-manager" 2>/dev/null || true
# Keep OCR models under share/pdfz-nightly so the Arch nightly package can install
# side-by-side with stable com.pintaz.pdfz without file conflicts on /usr/share/pdfz.
if [[ -d "$stage/share/pdfz" ]]; then
  mv "$stage/share/pdfz" "$stage/share/pdfz-nightly"
fi
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
