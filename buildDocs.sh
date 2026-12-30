#!/bin/sh
set -eu
cd "$(dirname "$0")"

build=.build/docc
site=.build/docs

xcodebuild docbuild -quiet \
    -project DepictionKit.xcodeproj \
    -scheme DepictionKit \
    -destination generic/platform=iOS \
    -derivedDataPath "$build" \
    CODE_SIGNING_ALLOWED=NO \
    DOCC_HOSTING_BASE_PATH=DepictionKit

rm -rf "$site"
cp -R "$build/Build/Products/Debug-iphoneos/DepictionKit.doccarchive" "$site"
cat > "$site/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="en">
<meta charset="utf-8">
<title>DepictionKit</title>
<meta http-equiv="refresh" content="0; url=documentation/depictionkit/">
<a href="documentation/depictionkit/">DepictionKit documentation</a>
</html>
HTML
echo "Built the documentation in $site"
