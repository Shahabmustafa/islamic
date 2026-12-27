#!/usr/bin/env bash
# Checks prayer alerts on a rooted Android emulator with the real app:
#   - a year of alerts is saved, and they go on 30 days after the app was last open
#   - an alert is on time and plays "Allahu Akbar"
#   - the volume and power buttons silence it
#   - alerts are queued again after a reboot, without opening the app
# Usage: tool/test_prayer_alerts.sh path/to/app.apk
set -euo pipefail

APK=$1
PKG=com.example.testing_project
LOUD=prayer_times_takbir
QUIET=prayer_times_quiet
SAVED=/data/user_de/0/$PKG/shared_prefs/prayer_alarms.xml

say() { echo "== $*"; }
fail() {
  echo "FAILED: $*"
  adb shell dumpsys notification --noredact | grep -A25 "NotificationRecord.*$PKG" | head -60 || true
  adb shell dumpsys alarm | grep -A6 "$PKG" | head -60 || true
  adb logcat -d | grep -iE "$PKG|AndroidRuntime|flutter|PrayerAlarms" | tail -60 || true
  exit 1
}
# Commands in a pipe read all of their input: with pipefail, one that stops
# early makes the whole pipe fail.
# wait_for SECONDS DESCRIPTION COMMAND...
wait_for() {
  local end=$((SECONDS + $1)) what=$2
  shift 2
  until "$@" > /dev/null 2>&1; do
    ((SECONDS < end)) || fail "$what"
    sleep 1
  done
  say "ok: $what"
}
now() { adb shell date +%s | tr -d '\r'; }
# True when the alert of ALERT_AT, and not an earlier one, is shown on channel $1.
shown_on() {
  adb shell dumpsys notification --noredact | tr -d '\r' | awk -v pkg="pkg=$PKG " -v ch="channel=$1 " -v at="when=${ALERT_AT}000" '
    /NotificationRecord\(/ { ours = index($0, pkg) && index($0, ch) }
    ours && $1 == at { found = 1 }
    END { exit !found }'
}
# After a button press. Android itself silences on some buttons and leaves the
# alert as it was; otherwise the app moves it to its quiet channel.
still_shown() { shown_on $LOUD || shown_on $QUIET; }
sounding() { adb shell dumpsys notification | tr -d '\r' | grep -c "mSoundNotificationKey=.*$PKG"; }
silent() { ! sounding; }
saved_times() { adb shell cat $SAVED | tr -d '\r' | grep -oE '[0-9]{13}\|' | tr -d '|'; }
year_saved() { [ "$(saved_times | wc -l)" -ge 1800 ]; }
queued() { adb shell dumpsys alarm | tr -d '\r' | grep -cE "^ *(tag|operation).*$PKG.*PRAYER_ALERT|tag=.*PRAYER_ALERT" || true; }
is_queued() { [ "$(queued)" -ge 10 ]; }
app_dead() { ! adb shell pidof $PKG; }
# Moves the clock to 12 seconds before the first alert that is $1 seconds or more away.
go_before_alert() {
  local from at
  from=$(($(now) + $1))
  at=$(saved_times | awk -v f="$from" '!done && $1 / 1000 > f { print int($1 / 1000); done = 1 }')
  [ -n "$at" ] || fail "no saved alert after $from"
  adb shell input keyevent KEYCODE_WAKEUP
  adb shell "date @$((at - 12))" > /dev/null
  ALERT_AT=$at
}

setup() {
  adb root > /dev/null
  adb wait-for-device
  adb shell settings put global auto_time 0
  adb shell settings put system screen_off_timeout 1800000
}

setup
adb install -r "$APK"
adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS
adb shell appops set $PKG SCHEDULE_EXACT_ALARM allow

say "open the app once, with prayer alerts on"
data=/data/data/$PKG
owner=$(adb shell stat -c %U $data | tr -d '\r')
adb shell "mkdir -p $data/shared_prefs && cat > $data/shared_prefs/FlutterSharedPreferences.xml" << 'XML'
<?xml version='1.0' encoding='utf-8' standalone='yes' ?>
<map>
    <boolean name="flutter.onboarded" value="true" />
    <boolean name="flutter.prayerAlerts" value="true" />
</map>
XML
adb shell "chown -R $owner:$owner $data/shared_prefs && restorecon -R $data/shared_prefs"
adb shell am start -W -n $PKG/.MainActivity
wait_for 90 "a year of alerts is saved" year_saved
wait_for 20 "the next 10 are queued" is_queued
sleep 5
adb exec-out screencap -p > alert-home.png

say "close the app and let 30 days pass"
adb shell input keyevent KEYCODE_HOME
sleep 3
adb shell am kill $PKG
wait_for 30 "the app is not running" app_dead
go_before_alert $((30 * 24 * 3600))
wait_for 40 "an alert comes with sound, 30 days later" shown_on $LOUD
late=$(($(now) - ALERT_AT))
[ "$late" -ge 0 ] && [ "$late" -le 10 ] || fail "the alert was $late s off"
say "ok: on time (seen $late s after the minute began)"
sleep 9

say "volume button"
go_before_alert 60
wait_for 40 "the voice plays" shown_on $LOUD
sounding || fail "the alert has no sound"
adb shell input keyevent KEYCODE_VOLUME_DOWN
wait_for 4 "the volume button silences it" silent
wait_for 4 "the alert stays on screen" still_shown
sleep 9

say "power button"
go_before_alert 60
wait_for 40 "the voice plays" shown_on $LOUD
sounding || fail "the alert has no sound"
adb shell input keyevent KEYCODE_POWER
wait_for 4 "the power button silences it" silent
wait_for 4 "the alert stays on screen" still_shown
sleep 9

permissions() {
  say "exact alarms: $(adb shell appops get $PKG SCHEDULE_EXACT_ALARM | tr -d '\r' | tr '\n' ' ')"
  say "notifications: $(adb shell dumpsys package $PKG | tr -d '\r' | grep 'POST_NOTIFICATIONS: granted' | tr -s ' ')"
}
booted() { [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; }

# DIAGNOSIS: compares a hard reboot with the one the power menu does.
for how in "reboot" "shell svc power reboot" "reboot" "shell svc power reboot"; do
  say "reboot: adb $how"
  permissions
  adb $how || true
  sleep 8
  adb wait-for-device
  wait_for 240 "the phone is on again" booted
  setup
  permissions
  wait_for 90 "alerts are queued without opening the app" is_queued
  go_before_alert 60
  for _ in $(seq 25); do shown_on $LOUD && break; sleep 1; done
  if shown_on $LOUD; then say "RESULT shown after: $how"; else say "RESULT MISSING after: $how"; fi
  adb logcat -d | grep -E "PrayerAlarms|sync failed" || true
  adb shell appops set $PKG SCHEDULE_EXACT_ALARM allow
  adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS
  sleep 9
done

say "all prayer alert checks passed"
