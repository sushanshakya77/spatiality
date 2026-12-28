#!/bin/bash
# Changed for Spatiality by sushanshakya77, 2026. See NOTICE.
# Publishes the version in Resources/Info.plist as a GitHub release and updates the Homebrew cask.
# Needs gh and uv, and the certificate from make-certificate.sh. The notes come from CHANGELOG.md.
#
#   ./scripts/release.sh --dry-run    test, build and pack only
#   ./scripts/release.sh              the same, then publish
set -euo pipefail
cd "$(dirname "$0")/.."

repo=sushanshakya77/spatiality
tap=sushanshakya77/homebrew-tap
app=build/Spatiality.app
dmg=build/Spatiality.dmg
version="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Resources/Info.plist)"
tag="v$version"
fail() { echo "$1" >&2; exit 1; }

notes="$(awk -v v="## $version" 'index($0, v) == 1 { on = 1; next } /^## / { on = 0 } on' CHANGELOG.md)"
[[ -n "${notes//[[:space:]]/}" ]] || fail "CHANGELOG.md has no section for $version."

if [[ "${1:-}" != --dry-run ]]; then
    [[ -z "$(git status --porcelain)" ]] || fail "Commit your changes first."
    git fetch -q origin
    [[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || fail "Push main first."
    ! gh release view "$tag" -R "$repo" >/dev/null 2>&1 || fail "$tag exists already. Raise the version in Resources/Info.plist."
    [[ "$(gh run list -R "$repo" --workflow ci.yml --commit "$(git rev-parse HEAD)" --json conclusion --jq '.[0].conclusion')" == success ]] || fail "CI has not passed for this commit."
fi

./scripts/test.sh
./scripts/build.sh

# An Apple Development certificate would publish the email address of its owner.
signature="$(/usr/bin/codesign -dvv "$app" 2>&1)"
[[ "$(grep '^Authority=' <<<"$signature")" == "Authority=Spatiality" ]] || fail "Not signed with the Spatiality certificate. Run scripts/make-certificate.sh."

! grep -rqaF "$HOME" "$app" || fail "The app contains the path of your home folder."

./scripts/make-dmg.sh
(cd build && shasum -a 256 Spatiality.dmg | tee Spatiality.dmg.sha256)
[[ "${1:-}" != --dry-run ]] || { echo "Packed $tag, not published."; exit 0; }

gh release create "$tag" -R "$repo" --target "$(git rev-parse HEAD)" --title "spatiality. $version" --notes "$notes" "$dmg" "$dmg.sha256"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
gh repo clone "$tap" "$work/tap" -- -q
sed -i '' -e "s/^  version .*/  version \"$version\"/" -e "s/^  sha256 .*/  sha256 \"$(cut -d' ' -f1 "$dmg.sha256")\"/" "$work/tap/Casks/spatiality.rb"
git -C "$work/tap" commit -qam "chore: update Spatiality to $version"
git -C "$work/tap" push -q
echo "Published $tag"
