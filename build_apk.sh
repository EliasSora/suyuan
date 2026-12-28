#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")" && pwd)"
SDK="${ANDROID_HOME:-/opt/android-sdk}"
BT="$SDK/build-tools/35.0.0"
PLATFORM="$SDK/platforms/android-35/android.jar"
OUT_DIR="$APP_DIR/build"
APK_OUT="$APP_DIR/溯源伴学-手机版.apk"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/res_flat" "$OUT_DIR/gen" "$OUT_DIR/classes" "$OUT_DIR/dex"

echo "[1/6] Compiling resources with aapt2..."
"$BT/aapt2" compile --dir "$APP_DIR/res" -o "$OUT_DIR/res_flat.zip"

echo "[2/6] Linking APK resources & assets..."
"$BT/aapt2" link -o "$OUT_DIR/unsigned.apk" \
  -I "$PLATFORM" \
  --manifest "$APP_DIR/AndroidManifest.xml" \
  --java "$OUT_DIR/gen" \
  -A "$APP_DIR/assets" \
  --auto-add-overlay \
  "$OUT_DIR/res_flat.zip"

echo "[3/6] Compiling Java sources..."
javac -encoding UTF-8 -source 11 -target 11 \
  -cp "$PLATFORM" \
  -d "$OUT_DIR/classes" \
  $(find "$OUT_DIR/gen" "$APP_DIR/src" -name "*.java")

echo "[4/6] Dexing bytecode with d8..."
"$BT/d8" --lib "$PLATFORM" --min-api 24 --output "$OUT_DIR/dex" \
  $(find "$OUT_DIR/classes" -name "*.class")

echo "[5/6] Packing classes.dex & zipalign..."
(cd "$OUT_DIR/dex" && zip -q "$OUT_DIR/unsigned.apk" classes.dex)
"$BT/zipalign" -f 4 "$OUT_DIR/unsigned.apk" "$OUT_DIR/aligned.apk"

echo "[6/6] Signing APK..."
KS="$OUT_DIR/suyuan-release.keystore"
keytool -genkeypair -v -keystore "$KS" -storepass suyuan123 -keypass suyuan123 \
  -alias suyuan -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=SuyuanBanxue, OU=Mobile, O=Suyuan, L=Beijing, S=Beijing, C=CN" >/dev/null 2>&1

"$BT/apksigner" sign --ks "$KS" --ks-pass pass:suyuan123 --key-pass pass:suyuan123 \
  --ks-key-alias suyuan --out "$APK_OUT" "$OUT_DIR/aligned.apk"

"$BT/apksigner" verify --verbose "$APK_OUT" | head -n 10
ls -lh "$APK_OUT"
