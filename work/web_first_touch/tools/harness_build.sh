#!/bin/bash
# harness_build.sh: the small app into served/harness.
set -eu; here="$(cd "$(dirname "$0")" && pwd)"; cd "$here/harness"
flutter pub get > /dev/null; flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --wasm --output="$here/served/harness"; echo "built $here/served/harness"
