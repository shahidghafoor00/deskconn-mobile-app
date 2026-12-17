#!/usr/bin/env bash
# Re-renders the golden screenshots in test/golden/goldens the way CI does: on Linux (x86-64), with
# the Flutter version CI uses. Screenshots drawn on macOS differ by a percent or two, enough to fail
# CI, so they are only ever rendered here. Needs Docker running.
set -euo pipefail

cd "$(dirname "$0")/.."
version=$(grep -m1 'flutter-version:' .github/workflows/main.yaml | awk '{print $2}')
echo "Rendering goldens with Flutter $version on Linux..."

docker run --rm --platform linux/amd64 -v "$PWD":/src:ro -v "$PWD/test/golden/goldens":/out ubuntu:24.04 bash -c "
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null && apt-get install -y -qq git curl unzip xz-utils ca-certificates >/dev/null
curl -sSL https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_$version-stable.tar.xz | tar -xJ -C /opt
git config --global --add safe.directory /opt/flutter
export PATH=/opt/flutter/bin:\$PATH
mkdir /work && cd /src && tar --exclude=./build --exclude=./.dart_tool -cf - . | tar -C /work -xf -
cd /work && flutter pub get >/dev/null
flutter test --update-goldens test/golden
cp test/golden/goldens/*.png /out/
"
echo "Updated test/golden/goldens."
