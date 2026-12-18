#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PACKAGE_DIR="$ROOT_DIR/JiakBa.swiftpm"
MANIFEST="$PACKAGE_DIR/Package.swift"
MODE="${1:-app}"
SDK_VERSION="$(xcrun --sdk macosx --show-sdk-version)"
SDK="$(xcrun --sdk macosx --show-sdk-path)"
SDK_MAJOR="${SDK_VERSION%%.*}"
MODULE_CACHE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/jiakba-module-cache.XXXXXX")"
trap 'rm -rf "$MODULE_CACHE_DIR"' EXIT

if (( SDK_MAJOR < 26 )); then
    printf 'macOS SDK %s is too old for the iOS 26 target. Update Command Line Tools and retry.\n' "$SDK_VERSION" >&2
    exit 2
fi

TOOLS_VERSION_FULL="$(sed -n 's#^// swift-tools-version: *\([0-9][0-9]*\.[0-9][0-9]*\).*$#\1#p' "$MANIFEST" | head -1)"
TOOLS_VERSION="${TOOLS_VERSION_FULL%%.*}"
SWIFTVER=5
if [[ "$TOOLS_VERSION" == 6 ]]; then
    SWIFTVER=6
fi

PLAYGROUND_CONTENTS="/Applications/Swift Playground.app/Contents"
PLAYGROUND_SDK="$PLAYGROUND_CONTENTS/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
MANIFEST_API="$PLAYGROUND_CONTENTS/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/pm/ManifestAPI"
MANIFEST_INTERFACE="$MANIFEST_API/AppleProductTypes.swiftmodule/$(uname -m)-apple-ios-macabi.swiftinterface"
if [[ -d "$PLAYGROUND_SDK" && -f "$MANIFEST_INTERFACE" ]]; then
    MANIFEST_TARGET="$(sed -n 's#^// swift-module-flags: -target \([^ ]*\).*$#\1#p' "$MANIFEST_INTERFACE" | head -1)"
    if [[ -z "$MANIFEST_TARGET" ]]; then
        printf 'Could not read the AppleProductTypes target from %s.\n' "$MANIFEST_INTERFACE" >&2
        exit 2
    fi
    mkdir -p "$MODULE_CACHE_DIR/manifest"
    printf 'Type-checking Package.swift against Swift Playground AppleProductTypes…\n'
    swiftc -D SWIFT_PACKAGE -D DEBUG -typecheck -parse-as-library \
        -module-name JiakBaPackageManifest \
        -module-cache-path "$MODULE_CACHE_DIR/manifest" \
        -swift-version "$SWIFTVER" \
        -package-description-version "$TOOLS_VERSION_FULL" \
        -sdk "$PLAYGROUND_SDK" \
        -target "$MANIFEST_TARGET" \
        -I "$MANIFEST_API" \
        -L "$MANIFEST_API" \
        "$MANIFEST"
else
    printf 'Skipping Package.swift typecheck: AppleProductTypes or the Swift Playground SDK was not found in %s.\n' \
        "$PLAYGROUND_CONTENTS" >&2
fi

APP_SDK="$SDK"
APP_SDK_LABEL="macOS SDK $SDK_VERSION"
PLAYGROUND_PLUGIN_DIR="$PLAYGROUND_CONTENTS/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/host/plugins"
PLAYGROUND_PLUGIN_SERVER=""
if [[ -d "$PLAYGROUND_SDK" && -f "$PLAYGROUND_PLUGIN_DIR/libSwiftUIMacros.dylib" ]]; then
    PLAYGROUND_PLUGIN_SERVER="$(xcrun --find swift-plugin-server 2>/dev/null || true)"
    if [[ -n "$PLAYGROUND_PLUGIN_SERVER" ]]; then
        APP_SDK="$PLAYGROUND_SDK"
        APP_SDK_LABEL="Swift Playground SDK"
    fi
fi

FILES=()
case "$MODE" in
    app)
        while IFS= read -r file; do
            FILES+=("$file")
        done < <(find "$PACKAGE_DIR" -name '*.swift' -not -name 'Package.swift' -not -path '*/.build/*' | sort)
        ;;
    --core)
        CANDIDATES=()
        EXCLUDED=()
        PRUNED_TYPES=()
        CORE_DIRS=(Model Content Systems Game)

        add_declared_types() {
            local source_file="$1"
            local declared_type
            while IFS= read -r declared_type; do
                [[ -n "$declared_type" ]] && PRUNED_TYPES+=("$declared_type")
            done < <(rg -o '(struct|class|enum|protocol|actor|typealias)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*' "$source_file" 2>/dev/null | sed -E 's/.*(struct|class|enum|protocol|actor|typealias)[[:space:]]+([A-Za-z_][A-Za-z0-9_]*).*/\2/' || true)
        }

        for directory in "${CORE_DIRS[@]}"; do
            while IFS= read -r file; do
                if rg -q '^[[:space:]]*import[[:space:]]+SwiftUI([[:space:]]|$)|^[[:space:]]*@(?:State|Binding|ObservedObject|StateObject|Environment|FocusState|GestureState|Namespace|AppStorage|SceneStorage|FetchRequest|SectionedFetchRequest|Query|Published)\b|^[[:space:]]*(?:(?:private|fileprivate|internal|public|open|final)[[:space:]]+)*(?:struct|class|enum)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[^\n]*:[^\n]*\bView\b|\bsome[[:space:]]+View\b' "$file"; then
                    EXCLUDED+=("$file")
                    add_declared_types "$file"
                else
                    CANDIDATES+=("$file")
                fi
            done < <(find "$PACKAGE_DIR/$directory" -name '*.swift' -not -path '*/.build/*' | sort)
        done
        CANDIDATES+=("$PACKAGE_DIR/Platform.swift")

        # Prune non-UI files that depend on types declared in excluded files.
        while true; do
            SURVIVORS=()
            changed=0
            for file in "${CANDIDATES[@]}"; do
                depends_on_excluded_type=0
                for declared_type in "${PRUNED_TYPES[@]}"; do
                    if rg -q "\\b${declared_type}\\b" "$file"; then
                        depends_on_excluded_type=1
                        break
                    fi
                done
                if (( depends_on_excluded_type )); then
                    EXCLUDED+=("$file")
                    add_declared_types "$file"
                    changed=1
                else
                    SURVIVORS+=("$file")
                fi
            done
            CANDIDATES=("${SURVIVORS[@]}")
            if (( changed == 0 )); then break; fi
        done

        FILES=("${CANDIDATES[@]}")
        printf 'Core mode selected %d files; excluded %d files containing SwiftUI views/wrappers or depending on those types.\n' \
            "${#FILES[@]}" "${#EXCLUDED[@]}"
        ;;
    *)
        printf 'Usage: %s [--core]\n' "$0" >&2
        exit 2
        ;;
esac

if (( ${#FILES[@]} == 0 )); then
    printf 'No Swift app source files found under %s.\n' "$PACKAGE_DIR" >&2
    exit 2
fi

if [[ "$MODE" == "--core" ]]; then
    printf 'Type-checking %d core Swift files with %s (Swift %s, Mac Catalyst)…\n' \
        "${#FILES[@]}" "$APP_SDK_LABEL" "$SWIFTVER"
else
    printf 'Type-checking %d Swift app files with %s (Swift %s, Mac Catalyst)…\n' \
        "${#FILES[@]}" "$APP_SDK_LABEL" "$SWIFTVER"
fi

if [[ -n "$PLAYGROUND_PLUGIN_SERVER" ]]; then
    swiftc -D SWIFT_PACKAGE -D DEBUG -typecheck -parse-as-library \
        -module-name JiakBa \
        -module-cache-path "$MODULE_CACHE_DIR" \
        -swift-version "$SWIFTVER" \
        -sdk "$APP_SDK" \
        -target "$(uname -m)-apple-ios26.0-macabi" \
        -Fsystem "$APP_SDK/System/iOSSupport/System/Library/Frameworks" \
        -I "$APP_SDK/System/iOSSupport/usr/lib/swift" \
        -external-plugin-path "$PLAYGROUND_PLUGIN_DIR#$PLAYGROUND_PLUGIN_SERVER" \
        "${FILES[@]}"
else
    swiftc -D SWIFT_PACKAGE -D DEBUG -typecheck -parse-as-library \
        -module-name JiakBa \
        -module-cache-path "$MODULE_CACHE_DIR" \
        -swift-version "$SWIFTVER" \
        -sdk "$APP_SDK" \
        -target "$(uname -m)-apple-ios26.0-macabi" \
        -Fsystem "$APP_SDK/System/iOSSupport/System/Library/Frameworks" \
        -I "$APP_SDK/System/iOSSupport/usr/lib/swift" \
        "${FILES[@]}"
fi
