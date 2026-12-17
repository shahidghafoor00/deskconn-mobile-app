install:
	flutter pub get

lint:
	dart analyze --fatal-infos

lint-fix:
	dart fix --apply

.PHONY: test
test:
	flutter test

check-format:
	dart format --output=none --set-exit-if-changed --line-length 120 lib test

# Golden screenshots are rendered on Linux, as CI checks them; needs Docker running.
goldens:
	tool/update_goldens.sh

format:
	dart format --line-length 120 lib test

# XConn Core's Dart build hook downloads and bundles the native library.
build-apk:
	flutter build apk --no-tree-shake-icons --target-platform android-arm64
