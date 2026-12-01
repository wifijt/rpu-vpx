#!/bin/bash
# rpu-vpx: install the ready-made Mac build (the rpu-vpx-macos zip) into VPX Standalone 10.8.1 (Apple silicon).
# Puts the RPU libpinmame into the app and re-signs it for this Mac, and rpu_avr.dylib into ~/.pinmame/rpu.
#   bash install-macos.sh [path/to/VPinballX_BGFX.app]
set -e
cd "$(dirname "$0")"
APP=$1
if [ -z "$APP" ]; then                                  # the app: ~/Applications, else /Applications
  for a in "$HOME/Applications/VPinballX_BGFX.app" /Applications/VPinballX_BGFX.app; do
    [ -d "$a" ] && { APP=$a; break; }
  done
  [ -n "$APP" ] || { echo "VPX app not found in ~/Applications or /Applications: give its path"; exit 1; }
fi
[ -d "$APP" ] || { echo "VPX app not found at $APP"; exit 1; }
[ -f "$APP/Contents/Frameworks/libpinmame.3.7.0.dylib" ] ||
  { echo "$APP has no Contents/Frameworks/libpinmame.3.7.0.dylib: is it VPX Standalone 10.8.1?"; exit 1; }
[ -w "$APP/Contents/Frameworks" ] || { echo "can't write into $APP: run as a user who can, or with sudo"; exit 1; }
[ "$(uname -m)" = arm64 ] || { echo "this build is for Apple silicon; on an Intel Mac build from the repo"; exit 1; }
for f in libpinmame.3.7.0.dylib rpu/rpu_avr.dylib; do [ -f "$f" ] || { echo "$f is missing from this folder"; exit 1; }; done
xattr -dr com.apple.quarantine . 2>/dev/null || true   # downloaded files: macOS won't load them otherwise
echo "VPX: $APP"
cp libpinmame.3.7.0.dylib "$APP/Contents/Frameworks/libpinmame.3.7.0.dylib"
codesign --force --deep -s - "$APP"
DIR=${RPU_PLUGIN_DIR:-$HOME/.pinmame/rpu}
mkdir -p "$DIR"
cp rpu/rpu_avr.dylib "$DIR/rpu_avr.dylib"
echo "installed into $APP, and rpu_avr.dylib into $DIR"
echo "each game: bash add-game.sh <sketch>.ino.hex <name> <machine> [--sounds <folder>] [--table <table>.vpx]"
