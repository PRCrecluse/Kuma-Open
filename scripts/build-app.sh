#!/bin/zsh
# Builds a signed Kuma Open.app for distribution or launch-item use. For development,
# `swift run -c release iphone-use` can run the executable without creating an app bundle.
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="${CONFIG:-release}"
BUILD_ARCH="${BUILD_ARCH:-native}"
case "$CONFIG" in
  debug|release) ;;
  *) print -u2 -- "CONFIG must be debug or release."; exit 1 ;;
esac
case "$BUILD_ARCH" in
  native|arm64|x86_64) architectures=("$BUILD_ARCH") ;;
  universal) architectures=(arm64 x86_64) ;;
  *) print -u2 -- "BUILD_ARCH must be native, arm64, x86_64, or universal."; exit 1 ;;
esac
if [[ -n "${APP_VERSION:-}" && ! "$APP_VERSION" =~ '^[0-9]+\.[0-9]+\.[0-9]+$' ]]; then
  print -u2 -- "APP_VERSION must be a numeric version such as 0.2.0."
  exit 1
fi
if [[ -n "${APP_BUILD:-}" && ! "$APP_BUILD" =~ '^[1-9][0-9]*$' ]]; then
  print -u2 -- "APP_BUILD must be a positive integer."
  exit 1
fi
# The Git tag is the single source of truth for the version the window header shows.
# Without an explicit APP_VERSION, a local build takes the nearest release tag, so the
# header never falls back to a hand-maintained number that drifts from the release.
if [[ -z "${APP_VERSION:-}" ]]; then
  nearest_tag="$(git describe --tags --abbrev=0 2>/dev/null || true)"
  if [[ "$nearest_tag" =~ '^v[0-9]+\.[0-9]+\.[0-9]+' ]]; then
    # Prerelease tags contribute their numeric part, matching the app bundle format.
    APP_VERSION="${${nearest_tag#v}%%-*}"
  fi
fi
if [[ -z "${APP_BUILD:-}" ]]; then
  commit_count="$(git rev-list --count HEAD 2>/dev/null || true)"
  if [[ "$commit_count" =~ '^[1-9][0-9]*$' ]]; then
    APP_BUILD="$commit_count"
  fi
fi

binary_paths=()
for architecture in "${architectures[@]}"; do
  build_args=(-c "$CONFIG")
  [[ "$architecture" == native ]] || build_args+=(--arch "$architecture")
  swift build -j 5 "${build_args[@]}" -Xswiftc -file-prefix-map -Xswiftc "$PWD=." -Xswiftc -debug-prefix-map -Xswiftc "$PWD=."
  bin_dir="$(swift build "${build_args[@]}" --show-bin-path)"
  binary_paths+=("$bin_dir/iphone-use")
done

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
APP="$stage/Kuma Open.app"
APP_VERSION="${APP_VERSION:-0.2.0}"
APP_BUILD="${APP_BUILD:-2}"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
if (( ${#binary_paths[@]} == 1 )); then
  cp "${binary_paths[1]}" "$APP/Contents/MacOS/iphone-use"
else
  # Build each architecture with SwiftPM's native backend, then merge before signing.
  lipo -create "${binary_paths[@]}" -output "$APP/Contents/MacOS/iphone-use"
fi
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Sources/iPhoneUse/Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cp LICENSE "$APP/Contents/Resources/LICENSE"
cp NOTICE.md "$APP/Contents/Resources/NOTICE.md"
mkdir -p "$APP/Contents/Resources/LICENSES"
cp LICENSES/*.txt "$APP/Contents/Resources/LICENSES/"
if [[ "$CONFIG" == release ]]; then strip -S "$APP/Contents/MacOS/iphone-use"; fi
if [[ -n "${APP_VERSION:-}" ]]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $APP_VERSION" "$APP/Contents/Info.plist"
fi
if [[ -n "${APP_BUILD:-}" ]]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $APP_BUILD" "$APP/Contents/Info.plist"
fi

sign() { codesign --force --options runtime --entitlements Resources/iPhoneUse.entitlements --sign "$1" "$APP"; }
IDENTITY="${CODESIGN_IDENTITY:--}"
sign "$IDENTITY"
codesign --verify --strict "$APP"
mkdir -p build
ditto -c -k --norsrc --keepParent "$APP" build/Kuma-Open-macOS.zip
echo "built build/Kuma-Open-macOS.zip"
