#!/bin/zsh
# Brings the newest RustDesk release into Remote Desktop.
#
#   fork/sync-upstream.sh          merge, build, and install if it all passes
#   fork/sync-upstream.sh --check  only say whether a new release is out
#
# How it works: `main` is our product. RustDesk's releases are tags upstream.
# We merge release tags (never their in-progress master) into a sync/<tag>
# branch, rebuild the bridge, the Rust core and the app, and only then move
# main forward and push. If a merge conflicts, nothing changes on main: the
# script lists the files and stops, so they can be resolved by hand.
set -u
T=$HOME/Sites/rustdesk-toolchain
REPO=$HOME/Sites/rustdesk
export PATH=/opt/homebrew/bin:$HOME/.cargo/bin:$T/flutter/bin:$PATH
export VCPKG_ROOT=$T/vcpkg MACOSX_DEPLOYMENT_TARGET=12.3
cd $REPO

say() { print -- "$*"; }
fail() { say "STOPPED: $*"; git merge --abort 2>/dev/null; git checkout -q main; exit 1; }

[[ -z "$(git status --porcelain --untracked-files=no)" ]] || { say "STOPPED: main has uncommitted changes"; exit 1; }
git checkout -q main
git fetch -q --no-recurse-submodules upstream --tags --force || fail "could not fetch upstream"

latest=$(git tag -l | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
current=$(git tag -l | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | while read t; do git merge-base --is-ancestor $t main && echo $t; done | tail -1)
say "Upstream release: $latest. Remote Desktop is on: ${current:-unknown}."
[[ "$latest" == "$current" ]] && { say "Up to date."; exit 0; }
[[ "${1:-}" == "--check" ]] && { say "Update available: $latest"; exit 0; }

git checkout -q -B sync/$latest main
if ! git merge --no-edit -m "Merge RustDesk $latest" $latest > /tmp/rd_merge.log 2>&1; then
  files=$(git diff --name-only --diff-filter=U)
  say "Merge conflicts with RustDesk $latest in:"; say "$files"
  fail "resolve these on sync/$latest (our side lives mostly in common.dart's theme, common/widgets/sys.dart and src/fork.rs)"
fi
git submodule update --init --recursive -q

# The Rust-to-Dart bridge is generated, not committed.
flutter_rust_bridge_codegen --rust-input ./src/flutter_ffi.rs --dart-output ./flutter/lib/generated_bridge.dart \
  --c-output ./flutter/macos/Runner/bridge_generated.h > /tmp/rd_codegen.log 2>&1 || fail "bridge codegen failed (/tmp/rd_codegen.log)"
cp ./flutter/macos/Runner/bridge_generated.h ./flutter/ios/Runner/bridge_generated.h

(cd flutter && flutter pub get > /tmp/rd_pub.log 2>&1) || fail "flutter pub get failed (/tmp/rd_pub.log)"
(cd flutter && flutter analyze --no-fatal-infos --no-fatal-warnings lib > /tmp/rd_analyze.log 2>&1) || fail "Dart errors after the merge (/tmp/rd_analyze.log)"
$VCPKG_ROOT/vcpkg install --x-install-root=$VCPKG_ROOT/installed > /tmp/rd_vcpkg.log 2>&1 || fail "native deps failed (/tmp/rd_vcpkg.log)"
cargo build --locked --features hwcodec,flutter,unix-file-copy-paste --release > /tmp/rd_cargo.log 2>&1 || fail "Rust build failed (/tmp/rd_cargo.log)"
cp target/release/liblibrustdesk.dylib target/release/librustdesk.dylib
(cd flutter && FLUTTER_XCODE_ARCHS=arm64 FLUTTER_XCODE_ONLY_ACTIVE_ARCH=YES flutter build macos --release > /tmp/rd_flutter.log 2>&1) || fail "Mac app build failed (/tmp/rd_flutter.log)"
$T/sign_mac.sh > /tmp/rd_sign.log 2>&1 || fail "signing failed (/tmp/rd_sign.log)"

# Everything passed: move main forward and publish.
git add -A flutter/pubspec.lock flutter/macos/Podfile.lock 2>/dev/null
git diff --cached --quiet || git commit -q -m "Update lockfiles for RustDesk $latest"
git checkout -q main && git merge -q --ff-only sync/$latest && git branch -q -d sync/$latest
git push -q origin main --tags
say "Remote Desktop is now on RustDesk $latest. The Mac app is rebuilt and signed."
