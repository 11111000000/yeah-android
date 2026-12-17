#!/usr/bin/env bash
# i141: build the stock Emacs APK from the F-Droid recipe, no modifications.
# Inputs come from the nix devShell: ANDROID_SDK, ANDROID_NDK, autoconf,
# texinfo, ncurses (tic), jdk17.  Output: java/emacs-*.apk of the build tree.
set -euo pipefail
: "${ANDROID_JAR:?set ANDROID_JAR (android.jar of platform 34)}"
: "${ANDROID_CC:?set ANDROID_CC (NDK clang for aarch64)}"
: "${SDK_BUILD_TOOLS:?set SDK_BUILD_TOOLS (build-tools 34.0.0)}"
: "${ANDROID_NDK:?set ANDROID_NDK (ndk-bundle)}"
: "${EMACS_BRANCH:=emacs-31.1}"
: "${WORK:=/tmp/yeah-mobile-emacs}"
src="$WORK/emacs"
mkdir -p "$WORK"
[ -d "$src/.git" ] || git clone --depth 1 --branch "$EMACS_BRANCH" \
  https://github.com/emacs-mirror/emacs.git "$src"
cd "$src"
./autogen.sh
./configure --with-android="$ANDROID_JAR" \
  ANDROID_CC="$ANDROID_CC" \
  SDK_BUILD_TOOLS="$SDK_BUILD_TOOLS" \
  --with-gnutls=no --without-android-debug
make all
ls -lh "$src"/java/emacs-*.apk
