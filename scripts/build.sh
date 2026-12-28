#!/bin/bash
# Changed for Spatiality by sushanshakya77, 2026. See NOTICE.
# Builds build/Spatiality.app. "install" also replaces the copy in /Applications and opens it.
# Signs with SIGN_IDENTITY if set, else the certificate from make-certificate.sh, else the first Apple Development
# certificate that still works. Without any, macOS asks for the audio permission again after each changed build.
set -euo pipefail
cd "$(dirname "$0")/.."

id=np.com.sushanshakya.spatiality
final=build/Spatiality.app
target=/Applications/Spatiality.app
# Assembled outside the project: codesign rejects the extended attributes that Finder and
# iCloud add to files in folders such as Desktop and Documents.
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
app="$work/Spatiality.app"

# find-identity also lists revoked certificates, and macOS reports an app signed with one as malware.
find_identity() {
    local hash
    for hash in $(security find-identity -v -p codesigning | awk '/Apple Development/ { print $2 }'); do
        security find-certificate -a -Z -p | awk -v h="$hash" '/^SHA-1/ { on = $3 == h } on && /BEGIN/,/END/' > "$work/certificate.pem"
        security verify-cert -c "$work/certificate.pem" -p codeSign -R ocsp >/dev/null 2>&1 && echo "$hash" && return
    done
    echo "No working certificate found, signing without one" >&2
}
sign() { /usr/bin/codesign --force --timestamp=none --identifier "$id" "$@" "$app"; }

# macOS picks the design by the SDK version in the binary. Swift packages record the minimum macOS there.
swift build -c release --product Spatiality -Xlinker -platform_version -Xlinker macos -Xlinker 26.0 -Xlinker "$(xcrun --show-sdk-version)"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" build
cp "$(swift build -c release --show-bin-path)/Spatiality" "$app/Contents/MacOS/Spatiality"
strip -Sx "$app/Contents/MacOS/Spatiality" # debug information holds the home folder of whoever builds it
cp Resources/Info.plist "$app/Contents/Info.plist"

cp Resources/MenuBar*.svg "$app/Contents/Resources/"
# Assets.car holds the layered glass icon.
xcrun actool Resources/AppIcon.icon --compile "$app/Contents/Resources" --app-icon AppIcon --platform macosx --target-device mac \
    --minimum-deployment-target 26.0 --output-partial-info-plist "$work/icon.plist" --errors --warnings >"$work/actool.log"
[[ -f "$app/Contents/Resources/Assets.car" ]] || { cat "$work/actool.log" >&2; exit 1; } # actool exits 0 even when it fails

xattr -cr "$app"
store="${SIGN_STORE:-$HOME/Library/Application Support/Spatiality Signing}"
if [[ -n "${SIGN_IDENTITY:-}" ]]; then
    sign --sign "$SIGN_IDENTITY"
elif [[ -e "$store/signing.keychain-db" ]]; then
    security unlock-keychain -p "$(cat "$store/password")" "$store/signing.keychain-db"
    sign --keychain "$store/signing.keychain-db" --sign "$(cat "$store/identity")"
else
    identity="$(find_identity)"
    sign --sign "${identity:--}"
fi
rm -rf "$final"
ditto --norsrc --noextattr "$app" "$final"
echo "Built $final"

[[ "${1:-}" == install ]] || exit 0

if [[ -e "$target" && "$(defaults read "$target/Contents/Info" CFBundleIdentifier)" != "$id" ]]; then
    echo "Not replacing $target: it is a different app." >&2
    exit 1
fi
running() { pgrep -f "^$target/Contents/MacOS/Spatiality$" >/dev/null; }
if running; then
    osascript -e "tell application id \"$id\" to quit"
    for _ in {1..25}; do running || break; sleep 0.2; done
    if running; then echo "Spatiality did not quit. Quit it and try again." >&2; exit 1; fi
fi
rm -rf "$target"
ditto "$final" "$target"
open "$target"
echo "Installed $target"
