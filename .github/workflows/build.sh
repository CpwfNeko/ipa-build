#!/bin/bash
# 通用打包脚本：src 里放 .m 文件，res 里放 Info.plist，自动出 ipa
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"
APP_NAME=$(grep -A1 CFBundleExecutable "$ROOT/res/Info.plist" | grep string | sed 's/.*<string>\(.*\)<\/string>.*/\1/' | tr -d ' \r')
[ -z "$APP_NAME" ] && APP_NAME=MyApp
BUILD="$ROOT/build"; APP="$BUILD/$APP_NAME.app"; OBJ="$BUILD/obj"
rm -rf "$BUILD"; mkdir -p "$OBJ" "$APP"

if command -v xcrun >/dev/null 2>&1; then
  SDK="$(xcrun --sdk iphoneos --show-sdk-path)"; CC=xcrun; LDEXTRA=()
else
  TC=/home/user/toolchain/clang+llvm-18.1.8-x86_64-linux-gnu-ubuntu-18.04
  SDK=/home/user/toolchain/sdks-src/iPhoneOS16.5.sdk
  export LD_LIBRARY_PATH=/home/user/toolchain/libshim
  CC="$TC/bin/clang"; LDEXTRA=(-fuse-ld=lld -Wl,-dead_strip)
fi

BASE=(-target arm64-apple-ios14.0 -isysroot "$SDK" -fobjc-arc -fblocks -std=gnu11 -O2
      -ffunction-sections -fdata-sections -DNDEBUG=1 -Wno-deprecated-declarations
      -Wno-unused-variable -Wno-unused-function -I "$ROOT/src")

shopt -s nullglob
for src in "$ROOT"/src/*.m; do
  n=$(basename "$src" .m); echo "  [CC] $n.m"
  $CC "${BASE[@]}" -c "$src" -o "$OBJ/$n.o"
done

echo "  [LD] $APP_NAME"
$CC "${BASE[@]}" "${LDEXTRA[@]}" -o "$APP/$APP_NAME" "$OBJ"/*.o \
  -framework UIKit -framework Foundation -framework CoreGraphics -framework QuartzCore \
  -framework CoreFoundation -framework WebKit -framework QuickLook -framework AVFoundation \
  -framework AVKit -framework Photos -framework PhotosUI -framework UserNotifications \
  -framework CoreServices -framework UniformTypeIdentifiers -framework SafariServices \
  -framework MessageUI -framework StoreKit -framework MediaPlayer -framework CoreLocation \
  -framework Security -framework ImageIO -framework CoreText -framework CoreImage

cp "$ROOT/res/Info.plist" "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"
cp "$ROOT/res"/AppIcon*.png "$APP/" 2>/dev/null || true
cp "$ROOT/res"/iTunesArtwork*.png "$APP/" 2>/dev/null || true

if command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - --timestamp=none --entitlements "$ROOT/res/entitlements.plist" "$APP"
else
  /home/user/toolchain/apple-codesign-0.29.0-x86_64-unknown-linux-musl/rcodesign \
    sign --entitlements-xml-file "$ROOT/res/entitlements.plist" "$APP" >/dev/null
fi

IPA="$ROOT/$APP_NAME.ipa"
rm -f "$IPA"; rm -rf "$BUILD/Payload"; mkdir -p "$BUILD/Payload"
cp -R "$APP" "$BUILD/Payload/"
( cd "$BUILD" && zip -qry "$IPA" Payload )
echo; echo "IPA: $IPA"
