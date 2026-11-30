#!/bin/zsh
# Publish a not-eepy release: build the notarized app and its update feed, then upload both
# to a new GitHub release. Installed copies find it through the feed on their next check.
#
#   scripts/release.sh <version>    e.g. scripts/release.sh 1.1.0, tagged v1.1.0
set -euo pipefail

ROOT=${0:A:h:h}
VERSION="${1:?usage: scripts/release.sh <version>}"

"$ROOT/scripts/build-app.sh" --release "$VERSION"
gh release create "v$VERSION" \
  "$ROOT/dist/not-eepy-$VERSION.zip" \
  "$ROOT/dist/appcast.xml" \
  --title "not-eepy $VERSION" \
  --generate-notes
