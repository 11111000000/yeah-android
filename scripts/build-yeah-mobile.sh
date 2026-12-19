#!/usr/bin/env bash
# Yeah Mobile builder (reproducible): Emacs APK + the Yeah agent baked in.
# Run: nix develop -c ./scripts/build-yeah-mobile.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
BUILD="${YEAH_MOBILE_BUILD:-$HERE/build}"
SRC="$BUILD/emacs"
OUT="$HERE/artifacts"
PAYLOAD="$HERE/payload/yeah-mobile"
BT="${YEAH_MOBILE_BUILD_TOOLS:-$HOME/android-toolchain/android-14}"
NDK="${YEAH_MOBILE_NDK:-$HOME/android-toolchain/android-ndk-r27c}"
JAR="${YEAH_MOBILE_JAR:-$HOME/android-toolchain/android-36/android.jar}"
CC="${YEAH_MOBILE_CC:-$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android22-clang}"
LOGO="${YEAH_LOGO:-$HERE/branding/logo.svg}"
VER="${YEAH_MOBILE_VERSION:-v0.9}"

mkdir -p "$BUILD" "$OUT"

# Upstream android ports of the dependencies: TLS, text shaping,
# images and xml (java/INSTALL, sections GNUTLS through LIBXML2).
"$HERE/scripts/build-android-deps.sh" >/dev/null
NDK_PATH=$(cat "$BUILD/deps/ndk-path.txt")

[ -d "$SRC/.git" ] || git clone -q --depth 1 --branch emacs-31.1 \
  https://github.com/emacs-mirror/emacs.git "$SRC"

grep -q yeahMobileBootstrap "$SRC/java/org/gnu/emacs/EmacsApplication.java" || \
  git -C "$SRC" apply "$HERE/patches/EmacsApplication-bootstrap.patch"

sed -i 's/package="org.gnu.emacs"/package="org.yeah.mobile"/; s/android:label="Emacs"/android:label="Yeah Mobile"/' \
  "$SRC/java/AndroidManifest.xml.in"
grep -q custom-package "$SRC/java/Makefile.in" || \
  sed -i 's|$(AAPT) p -I "$(ANDROID_JAR)" -F $@|$(AAPT) p -I "$(ANDROID_JAR)" -F $@ --custom-package org.gnu.emacs|; s|-J $(dir $@) -M AndroidManifest.xml|--custom-package org.gnu.emacs -J $(dir $@) -M AndroidManifest.xml|' \
  "$SRC/java/Makefile.in"

cat > "$SRC/java/res/drawable/emacs_foreground.xml" <<'ICON'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
  android:width="108dp" android:height="108dp"
  android:viewportWidth="48" android:viewportHeight="48">
  <group android:scaleX="0.95" android:scaleY="0.95" android:pivotX="24" android:pivotY="24">
    <path android:pathData="M9.5,10.5 L24,26.5 M38.5,10.5 L24,26.5 M24,26.5 L24,39"
      android:strokeColor="#FFFFFF" android:strokeWidth="3.4"
      android:strokeLineCap="round" android:strokeLineJoin="round" android:fillColor="#00000000"/>
    <path android:fillColor="#FFFFFF" android:pathData="M6.4,10.5 a3.1,3.1 0 1,0 6.2,0 a3.1,3.1 0 1,0 -6.2,0 Z"/>
    <path android:fillColor="#FFFFFF" android:pathData="M35.4,10.5 a3.1,3.1 0 1,0 6.2,0 a3.1,3.1 0 1,0 -6.2,0 Z"/>
  </group>
</vector>
ICON
magick -background "#3D3D6B" "$LOGO" -resize 192x192 "$SRC/java/res/mipmap/emacs_icon.png"

cd "$SRC"
./autogen.sh
./configure --with-android="$JAR" ANDROID_CC="$CC" \
  SDK_BUILD_TOOLS="$BT" --without-android-debug \
  "--with-ndk-path=$NDK_PATH" \
  --with-gnutls --with-harfbuzz \
  --with-png --with-jpeg --with-gif --with-xml2
make

STAGE="$BUILD/stage-$VER"
mkdir -p "$STAGE"
cd "$STAGE"
nix-shell -p unzip --run "unzip -qo $SRC/java/emacs-31.1-22-arm64-v8a.apk" >/dev/null
cp -r "$PAYLOAD" assets/yeah-mobile
mkdir -p assets/fonts
cp "$HERE"/branding/fonts/*.ttf assets/fonts/
printf '(defconst yeah-mobile-version "%s" "Yeah Mobile release version.")\n(provide (quote yeah-mobile-version))\n' \
  "$VER" > assets/yeah-mobile/yeah/version.el
nix-shell -p zip --run "zip -qr $OUT/yeah-mobile-$VER-arm64.apk . -x resources.arsc && zip -q0 $OUT/yeah-mobile-$VER-arm64.apk resources.arsc" >/dev/null
"$BT/zipalign" -f 4 "$OUT/yeah-mobile-$VER-arm64.apk" "$OUT/aligned.apk"
nix-shell -p jdk17 --run "$BT/apksigner sign --ks $SRC/java/emacs.keystore --ks-pass pass:emacs1 --out $OUT/yeah-mobile-$VER-arm64.apk $OUT/aligned.apk" >/dev/null
nix-shell -p jdk17 --run "$BT/apksigner verify $OUT/yeah-mobile-$VER-arm64.apk" >/dev/null

echo "== 5. splash gate: каждая сборка несёт splash =="
python3 "$HERE/scripts/check-splash.py" "$OUT/yeah-mobile-$VER-arm64.apk" "$VER"

echo "OK: $OUT/yeah-mobile-$VER-arm64.apk"
