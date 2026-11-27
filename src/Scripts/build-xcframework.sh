#!/bin/bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NATIVE_SOURCE="$ROOT/../external/SDWebImage"
OUTPUT="$ROOT/Frameworks/SDWebImage.xcframework"
EXPECTED_VERSION="5.21.7"

if ! command -v xcodebuild >/dev/null 2>&1; then
    echo "xcodebuild is required to build SDWebImage." >&2
    exit 1
fi

if [[ ! -d "$NATIVE_SOURCE/.git" && ! -f "$NATIVE_SOURCE/.git" ]]; then
    echo "SDWebImage submodule is not initialized. Run: git submodule update --init external/SDWebImage" >&2
    exit 1
fi

NATIVE_VERSION="$(git -C "$NATIVE_SOURCE" describe --tags --exact-match HEAD 2>/dev/null || true)"
if [[ "$NATIVE_VERSION" != "$EXPECTED_VERSION" ]]; then
    echo "Expected SDWebImage $EXPECTED_VERSION, found '${NATIVE_VERSION:-an untagged revision}'." >&2
    exit 1
fi

if [[ -e "$OUTPUT" && "${OVERWRITE:-0}" != "1" ]]; then
    echo "Refusing to replace existing $OUTPUT. Re-run with OVERWRITE=1 to confirm." >&2
    exit 1
fi

BUILD_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sdwebimage-xcframework.XXXXXX")"
BACKUP=""

restore_on_failure() {
    status=$?
    if [[ -n "$BACKUP" && -e "$BACKUP" && ! -e "$OUTPUT" ]]; then
        mv "$BACKUP" "$OUTPUT"
    fi
    rm -rf "$BUILD_ROOT"
    exit "$status"
}
trap restore_on_failure EXIT

cp -R "$NATIVE_SOURCE/Configs" "$BUILD_ROOT/Configs"

(
    cd "$NATIVE_SOURCE"
    build_platform() {
        local platform="$1"
        local destination="$2"

        xcodebuild build \
            -project SDWebImage.xcodeproj \
            -destination "$destination" \
            -scheme SDWebImage \
            -configuration Release \
            -xcconfig "$BUILD_ROOT/Configs/Dynamic.xcconfig" \
            -derivedDataPath "$BUILD_ROOT/build/DerivedData" \
            "CONFIGURATION_BUILD_DIR=$BUILD_ROOT/build/$platform/" \
            BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
            ONLY_ACTIVE_ARCH=NO
    }

    build_platform iOS "generic/platform=iOS"
    build_platform iOSSimulator "generic/platform=iOS Simulator"
    build_platform macOS "generic/platform=macOS"
    build_platform tvOS "generic/platform=tvOS"
    build_platform tvOSSimulator "generic/platform=tvOS Simulator"
    build_platform macCatalyst "generic/platform=macOS,variant=Mac Catalyst"

    for platform in iOS iOSSimulator macOS tvOS tvOSSimulator macCatalyst; do
        framework="$BUILD_ROOT/build/$platform/SDWebImage.framework"
        info="$framework/Info.plist"
        if [[ ! -f "$info" ]]; then
            info="$framework/Versions/A/Resources/Info.plist"
        fi
        version="$(plutil -extract CFBundleShortVersionString raw -o - "$info" 2>/dev/null || true)"
        if [[ "$version" != "$EXPECTED_VERSION" ]]; then
            echo "Expected $platform framework version $EXPECTED_VERSION, found '${version:-unknown}'." >&2
            exit 1
        fi
    done

    xcodebuild -create-xcframework \
        -framework "$BUILD_ROOT/build/iOS/SDWebImage.framework" \
        -framework "$BUILD_ROOT/build/iOSSimulator/SDWebImage.framework" \
        -framework "$BUILD_ROOT/build/macOS/SDWebImage.framework" \
        -framework "$BUILD_ROOT/build/tvOS/SDWebImage.framework" \
        -framework "$BUILD_ROOT/build/tvOSSimulator/SDWebImage.framework" \
        -framework "$BUILD_ROOT/build/macCatalyst/SDWebImage.framework" \
        -output "$BUILD_ROOT/build/SDWebImage.xcframework"
)

GENERATED="$BUILD_ROOT/build/SDWebImage.xcframework"
if [[ ! -f "$GENERATED/Info.plist" ]]; then
    echo "Native build did not produce an XCFramework at $GENERATED." >&2
    exit 1
fi

mkdir -p "$(dirname "$OUTPUT")"
if [[ -e "$OUTPUT" ]]; then
    BACKUP="$BUILD_ROOT/previous-xcframework"
    mv "$OUTPUT" "$BACKUP"
fi

mv "$GENERATED" "$OUTPUT"
BACKUP=""
echo "Installed SDWebImage $EXPECTED_VERSION at $OUTPUT"
