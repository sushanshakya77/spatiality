#!/bin/bash
# Builds build/Spatiality.app. "install" also replaces the copy in /Applications and opens it.
# Signs with the first Apple Development certificate that still works, or with SIGN_IDENTITY if set. Without a
# certificate macOS asks for the audio permission again after each changed build.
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
identity="${SIGN_IDENTITY:-$(find_identity)}"

swift build -c release --product Spatiality
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$work/AppIcon.iconset" build
cp "$(swift build -c release --show-bin-path)/Spatiality" "$app/Contents/MacOS/Spatiality"
cp Resources/Info.plist "$app/Contents/Info.plist"

icon=Resources/AppIcon.png
for s in 16 32 128 256; do
    sips -z $s $s "$icon" --out "$work/AppIcon.iconset/icon_${s}x${s}.png" >/dev/null
    sips -z $((s * 2)) $((s * 2)) "$icon" --out "$work/AppIcon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
cp "$icon" "$work/AppIcon.iconset/icon_512x512.png"
iconutil -c icns "$work/AppIcon.iconset" -o "$app/Contents/Resources/AppIcon.icns"

xattr -cr "$app"
/usr/bin/codesign --force --timestamp=none --sign "${identity:--}" --identifier "$id" "$app"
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
