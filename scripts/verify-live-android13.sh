#!/usr/bin/env bash
set -euo pipefail
if [[ "$RELEASE_BUILD" == true ]]; then
  ./gradlew --no-daemon :app:assembleDebug
fi
pkg=com.waed.widget.preview
adb install app/build/outputs/apk/debug/app-debug.apk
adb shell am start -n "$pkg/com.waed.widget.MainActivity"
adb shell am broadcast -n "$pkg/com.waed.widget.EdWidgetProvider" -a com.waed.widget.REFRESH
for attempt in {1..15}; do
  if adb shell run-as "$pkg" cat shared_prefs/ed_cache.xml 2>/dev/null | grep -F Perth >/dev/null; then
    echo "Android 13 downloaded and recorded WA Health live figures."
    exit 0
  fi
  sleep 2
done
adb logcat -d -s WAEDWidget:W
exit 1
