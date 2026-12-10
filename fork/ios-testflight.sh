#!/bin/zsh
# Builds Remote Desktop for iPhone and uploads it to TestFlight.
# Signs with the App Store Connect API key (same key as Forte's release script),
# so Xcode doesn't need to be signed in.
set -e
T=$HOME/Sites/rustdesk-toolchain
REPO=$HOME/Sites/rustdesk
export PATH=/opt/homebrew/bin:$HOME/.cargo/bin:$T/flutter/bin:$PATH
set -a; source $HOME/Sites/Secure/forte-asc.env; set +a
KEY=$HOME/Sites/Secure/AuthKey_${ASC_KEY_ID}.p8
AUTH=(-allowProvisioningUpdates -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID" -authenticationKeyPath "$KEY")
TEAM=V4N2XUM457
BUILD=${BUILD_NUMBER:-$(date +%Y%m%d%H%M)}

cd $REPO
$T/build_ios_native.sh
grep -q "cargo exit 0" $T/cargo_ios.log || { echo "Rust iOS build failed: $T/cargo_ios.log"; exit 1; }

cd flutter
flutter build ios --release --config-only --build-number $BUILD
cd ios
rm -rf ../build/ios/RemoteDesktop.xcarchive ../build/ios/export
xcodebuild -workspace Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' -archivePath ../build/ios/RemoteDesktop.xcarchive \
  DEVELOPMENT_TEAM=$TEAM CODE_SIGN_STYLE=Automatic "${AUTH[@]}" archive -quiet

cat > /tmp/rd_export.plist <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>${DESTINATION:-upload}</string>
<key>teamID</key><string>$TEAM</string>
<key>signingStyle</key><string>automatic</string>
<key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
PL
xcodebuild -exportArchive -archivePath ../build/ios/RemoteDesktop.xcarchive -exportPath ../build/ios/export \
  -exportOptionsPlist /tmp/rd_export.plist "${AUTH[@]}"
echo "Uploaded build $BUILD to App Store Connect. It shows in TestFlight once Apple finishes processing."
