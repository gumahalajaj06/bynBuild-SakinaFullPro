#!/usr/bin/env bash
# Generates android/ and ios/ with the official Flutter templates (if missing),
# then patches app label + INTERNET permission. Safe to run repeatedly.
set -euo pipefail
if [ ! -d android ] || [ ! -d ios ]; then
  TMP="$(mktemp -d)"
  flutter create --org com.gumah --project-name sakinah --platforms=android,ios "$TMP/sakinah"
  [ -d android ] || cp -R "$TMP/sakinah/android" ./android
  [ -d ios ] || cp -R "$TMP/sakinah/ios" ./ios
  rm -rf "$TMP"
fi
python3 tool/patch_platforms.py
