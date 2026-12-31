#!/usr/bin/env bash
# Smoothness test on an Android emulator (x86_64, KVM), called from
# `ziyou-ci.sh package` on the android job after the release APK is in dist/.
#   1. builds x86_64 profile APKs: the perf test (integration_test/
#      xboard_perf_test.dart) and the real app (for cold-start timing)
#   2. boots an API 34 emulator (720x1560, 320 dpi = 360x780 dp, SwiftShader)
#   3. mock panel on the runner, reached from the emulator via adb reverse
#   4. runs the perf test, then cold-starts the real app 5 times with the
#      saved login (XB_FIRST_FRAME / XB_READY markers, profile builds only)
#   5. optional: profile arm64 APK for a real phone -> dist/profile/
# Report: $RUNNER_TEMP/ziyou-logs/perf/perf.md (in the build report).
# Never fails the build: problems are written to the report.
set -u
root="$(pwd)"
logs="$RUNNER_TEMP/ziyou-logs"
out="$logs/perf"
work="$RUNNER_TEMP/perf"
mkdir -p "$out" "$work"
pub='IVL40Zt5HSRFMkLhXy6rbLfP+ntqXtMAl5YOBpiB2xI='
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
export PATH="$sdk/platform-tools:$sdk/emulator:$PATH"
cmdline="$sdk/cmdline-tools/latest/bin"
img='system-images;android-34;google_apis;x86_64'
t0=$SECONDS
status="$work/status.txt"
: > "$status"
note() { echo "[perf +$((SECONDS - t0))s] $*"; echo "$*" >> "$status"; }

defines=(--dart-define=SITES_PUBKEY="$pub")
[ -f env.json ] && defines=(--dart-define-from-file=env.json "${defines[@]}")

build_apk() { # <name> <target-platform> [flutter args...]
  local name="$1" plat="$2"
  shift 2
  local s=$SECONDS
  rm -f build/app/outputs/flutter-apk/app-profile.apk
  if timeout 45m flutter build apk --profile --target-platform "$plat" \
    "${defines[@]}" "$@" > "$work/build-$name.log" 2>&1 &&
    [ -f build/app/outputs/flutter-apk/app-profile.apk ]; then
    cp build/app/outputs/flutter-apk/app-profile.apk "$work/$name.apk"
    note "build $name ok in $((SECONDS - s))s ($(du -h "$work/$name.apk" | cut -f1))"
    return 0
  fi
  note "build $name FAILED after $((SECONDS - s))s"
  grep -n -E "error|Error|FAILED|Exception" "$work/build-$name.log" | head -n 40
  tail -n 60 "$work/build-$name.log"
  return 1
}

report() {
  python3 .github/scripts/ziyou-perf-report.py "$work" "$out/perf.md" > /dev/null || {
    echo "perf report failed"
    { echo "# perf"; echo; echo '```'; cat "$status"; echo '```'; } > "$out/perf.md"
  }
}
trap report EXIT
trap 'exit 0' TERM INT

df -h / | tail -n 1
sudo rm -rf /usr/share/dotnet /opt/ghc /usr/local/.ghcup /usr/local/share/boost \
  /usr/local/lib/node_modules /opt/hostedtoolcache/CodeQL 2> /dev/null
df -h / | tail -n 1

# KVM for the emulator.
echo 'KERNEL=="kvm", GROUP="kvm", MODE="0666", OPTIONS+="static_node=kvm"' |
  sudo tee /etc/udev/rules.d/99-kvm4all.rules > /dev/null
sudo udevadm control --reload-rules
sudo udevadm trigger --name-match=kvm
sudo udevadm settle -t 30 2> /dev/null
[ -e /dev/kvm ] && sudo chmod 666 /dev/kvm
if [ -w /dev/kvm ]; then
  note "kvm ok ($(ls -la /dev/kvm))"
else
  note "no usable /dev/kvm: $(ls -la /dev/kvm 2>&1) vmx/svm=$(grep -c -E 'vmx|svm' /proc/cpuinfo) $(uname -r)"
fi

# Emulator image downloads while the APKs build.
# The runner's cmdline-tools can be older than the SDK repository format:
# install the current ones first and use those.
newest_cmdline() {
  local best="" bestv="0" d v
  for d in "$sdk"/cmdline-tools/*/; do
    [ -x "$d/bin/sdkmanager" ] || continue
    v="$(grep -m1 Pkg.Revision "$d/source.properties" 2> /dev/null | cut -d= -f2 | tr -d ' ')"
    if [ "$(printf '%s\n%s\n' "$bestv" "${v:-0}" | sort -V | tail -n 1)" = "${v:-0}" ]; then
      best="${d%/}"
      bestv="${v:-0}"
    fi
  done
  echo "$best/bin"
}
(
  yes | "$cmdline/sdkmanager" --licenses > /dev/null 2>&1
  "$cmdline/sdkmanager" --install "cmdline-tools;latest" > "$work/sdk.log" 2>&1
  cm="$(newest_cmdline)"
  echo "cmdline-tools: $cm" >> "$work/sdk.log"
  yes | "$cm/sdkmanager" --licenses > /dev/null 2>&1
  "$cm/sdkmanager" --install emulator platform-tools "$img" >> "$work/sdk.log" 2>&1
  echo "exit $?" >> "$work/sdk.log"
) &
sdk_pid=$!

for d in concord android/core/jni; do
  [ -d "$d" ] && (cd "$d" && rustup target add x86_64-linux-android > /dev/null 2>&1)
done

# B = this commit, A = the same app with the files in tools/perf_baseline_r12/
# swapped back in (round 12: the 7fb2dac versions of every file this round
# changed; name = path under lib/xboard with "/" written as "__").
# The older tools/perf_baseline/ (pre-smoothness) no longer compiles with the
# current code and is not used any more.
build_apk perf-test-B android-x64 -t integration_test/xboard_perf_test.dart || exit 0
cp "$work/perf-test-B.apk" "$work/perf-test.apk"
build_apk app-B android-x64 || note "cold start (after) skipped"
basedir=tools/perf_baseline_r12
swap_baseline() { # in | out
  local base rel dst
  for base in "$basedir"/*.dart.txt; do
    [ -f "$base" ] || continue
    rel="$(basename "$base" .dart.txt)"
    dst="lib/xboard/${rel//__//}.dart"
    [ -f "$dst" ] || continue
    if [ "$1" = in ]; then
      cp "$dst" "$work/keep-$rel.dart"
      cp "$base" "$dst"
    else
      cp "$work/keep-$rel.dart" "$dst"
    fi
  done
}
if ls "$basedir"/*.dart.txt > /dev/null 2>&1; then
  note "baseline A: $(ls "$basedir" | grep -c '.dart.txt') files from $basedir"
  swap_baseline in
  build_apk perf-test-A android-x64 -t integration_test/xboard_perf_test.dart || note "before build failed"
  build_apk app-A android-x64 || note "cold start (before) skipped"
  swap_baseline out
  git diff --stat -- lib/xboard | tail -n 1
fi

wait "$sdk_pid"
cmdline="$(newest_cmdline)"
note "sdk: $(grep -v '^\[' "$work/sdk.log" | tr '\r' '\n' | grep -v '^\s*$' | tail -n 3 | tr '\n' ' ')"
export ANDROID_AVD_HOME="$HOME/.android/avd"
mkdir -p "$ANDROID_AVD_HOME"
echo no | "$cmdline/avdmanager" create avd -n perf -k "$img" -d pixel_6 --force > "$work/avd.log" 2>&1 ||
  echo no | "$cmdline/avdmanager" create avd -n perf -k "$img" --force >> "$work/avd.log" 2>&1
cfg="$ANDROID_AVD_HOME/perf.avd/config.ini"
if [ ! -f "$cfg" ]; then
  note "avd not created: $(tr '\r' '\n' < "$work/avd.log" | grep -v '^\s*$' | grep -v '%' | tail -n 8 | tr '\n' ' ')"
  note "avds: $(find "$HOME" -maxdepth 4 -name '*.avd' 2> /dev/null | tr '\n' ' ')"
  exit 0
fi
sed -i -E '/^(hw\.lcd\.|hw\.ramSize|hw\.cpu\.ncore|hw\.gpu\.|hw\.keyboard|disk\.dataPartition)/d' "$cfg"
cat >> "$cfg" << 'EOF'
hw.lcd.width=720
hw.lcd.height=1560
hw.lcd.density=320
hw.ramSize=3072
hw.cpu.ncore=3
hw.gpu.enabled=yes
hw.gpu.mode=swiftshader_indirect
hw.keyboard=yes
disk.dataPartition.size=6G
EOF
emulator -avd perf -no-window -no-audio -no-boot-anim -no-snapshot \
  -gpu swiftshader_indirect -camera-back none -camera-front none \
  > "$work/emulator.log" 2>&1 &
adb wait-for-device
booted=0
for _ in $(seq 1 90); do
  if [ "$(adb shell getprop sys.boot_completed 2> /dev/null | tr -d '\r')" = 1 ]; then
    booted=1
    break
  fi
  sleep 5
done
if [ "$booted" != 1 ]; then
  note "emulator did not boot"
  tail -n 40 "$work/emulator.log"
  exit 0
fi
note "emulator booted at +$((SECONDS - t0))s"
sleep 20
adb shell svc power stayon true
adb shell settings put system screen_off_timeout 1800000
adb shell input keyevent 82
adb shell wm size > "$work/device.txt"
adb shell wm density >> "$work/device.txt"
adb shell getprop ro.build.version.release >> "$work/device.txt"
adb shell dumpsys SurfaceFlinger 2> /dev/null | grep -m 3 -i -E "refresh-rate|fps" >> "$work/device.txt"

# Mock panel: 100 extra nodes, 40 extra sites, long order / ticket / article lists.
port=8787
python3 tools/mock_xboard/mock_xboard.py --host 127.0.0.1 --port "$port" --pay-after 0 --quiet \
  > "$work/mock.log" 2>&1 &
for _ in $(seq 1 40); do
  curl -fs "http://127.0.0.1:$port/" > /dev/null && break
  sleep 0.5
done
curl -fs "http://127.0.0.1:$port/__mock/set?perf_nodes=100&perf_sites=40&perf_gift=60" > /dev/null || note "mock flags failed"
curl -fs "http://127.0.0.1:$port/__mock/perf_seed?orders=40&tickets=30&knowledge=40" >> "$work/mock.log" || note "mock seed failed"
adb reverse tcp:$port tcp:$port

aapt="$(ls -d "$sdk"/build-tools/* | sort -V | tail -n 1)/aapt2"
pkg="$("$aapt" dump packagename "$work/perf-test.apk" 2> /dev/null | tr -d '\r')"
echo "$pkg" > "$work/package.txt"

install_apk() { # <apk>
  adb install -r -g "$1" > "$work/install.log" 2>&1 || {
    note "install $(basename "$1") failed: $(tail -n 2 "$work/install.log" | tr '\n' ' ')"
    return 1
  }
}

# One pass of the smoothness test: fresh app data (so login is measured),
# log to perf-logcat-<variant><pass>.txt.
run_perf() { # <variant A|B> <pass>
  local v="$1" n="$2" log="$work/perf-logcat-$1$2.txt" s dead=0
  install_apk "$work/perf-test-$v.apk" || return 1
  adb shell pm clear "$pkg" > /dev/null 2>&1
  adb shell pm grant "$pkg" android.permission.POST_NOTIFICATIONS > /dev/null 2>&1
  [ -z "${act:-}" ] && act="$(adb shell cmd package resolve-activity --brief "$pkg" | tail -n 1 | tr -d '\r')"
  adb logcat -c
  adb logcat -v time flutter:V AndroidRuntime:E ActivityTaskManager:I '*:S' > "$log" 2>&1 &
  local lc=$!
  adb shell am start -W -n "$act" > /dev/null 2>&1
  s=$SECONDS
  while [ $((SECONDS - s)) -lt 900 ]; do
    grep -q XBPERF_DONE "$log" && break
    if [ -z "$(adb shell pidof "$pkg" | tr -d '\r')" ]; then
      dead=$((dead + 1))
      [ "$dead" -ge 3 ] && break
    else
      dead=0
    fi
    sleep 5
  done
  sleep 3
  adb shell dumpsys meminfo "$pkg" > "$work/meminfo-perf-$v$n.txt" 2>&1
  kill "$lc" 2> /dev/null
  adb shell am force-stop "$pkg"
  note "perf $v$n: $(grep -q XBPERF_DONE "$log" && echo done || echo NOT-finished) in $((SECONDS - s))s, starts=$(grep -c XBPERF_START "$log")"
}

# Cold starts of the real app with the saved login (data kept by install -r).
cold_runs() { # <variant>
  local v="$1" i
  install_apk "$work/app-$v.apk" || return 1
  for i in 1 2 3 4 5 6; do
    adb shell am force-stop "$pkg"
    sleep 4
    adb logcat -c
    adb logcat -v epoch flutter:V ActivityManager:I ActivityTaskManager:I AndroidRuntime:E '*:S' > "$work/cold-$v$i.txt" 2>&1 &
    local lp=$!
    sleep 1
    local t_launch
    t_launch="$(adb shell date +%s%3N | tr -d '\r')"
    adb shell am start -W -n "$act" > "$work/cold-start-$v$i.txt" 2>&1
    for _ in $(seq 1 60); do
      grep -q "XB_READY" "$work/cold-$v$i.txt" && break
      sleep 1
    done
    sleep 2
    kill "$lp" 2> /dev/null
    local total start_s base steps="" name ms
    total="$(grep -m 1 TotalTime "$work/cold-start-$v$i.txt" | tr -dc '0-9')"
    # ms from the process start (ActivityManager "Start proc" line, else the
    # launch command) to the app's markers, on the device clock.
    start_s="$(grep -m 1 "Start proc.*$pkg" "$work/cold-$v$i.txt" | awk '{print $1}')"
    base="$(awk -v s="$start_s" -v l="$t_launch" 'BEGIN { if (s != "") printf "%.0f", s * 1000; else if (l ~ /^[0-9]+$/) print l }')"
    while read -r name ms; do
      [ -n "$base" ] && [ -n "$ms" ] && steps="$steps $name=$((ms - base))"
    done < <(grep -o -E 'XB_(STEP [a-z_]+|FIRST_FRAME|READY home)[^@]*@[0-9]+' "$work/cold-$v$i.txt" |
      sed -E 's/XB_STEP ([a-z_]+).*@/\1 /; s/XB_FIRST_FRAME.*@/first_frame /; s/XB_READY home.*@/home_ready /')
    echo "variant=$v run=$i total=$total$steps" >> "$work/cold.txt"
  done
  sleep 3
  adb shell dumpsys meminfo "$pkg" > "$work/meminfo-app-$v.txt" 2>&1
}

act=""
: > "$work/cold.txt"
# Before (A) / after (B) interleaved on the same emulator.
for n in 1 2 3; do
  for v in A B; do
    [ -f "$work/perf-test-$v.apk" ] && run_perf "$v" "$n"
  done
done
for v in A B; do
  [ -f "$work/app-$v.apk" ] && cold_runs "$v"
done
note "cold start runs done"

adb emu kill > /dev/null 2>&1
note "emulator part done at +$((SECONDS - t0))s"

# Profile arm64 APK for a real phone (debug-signed like every Flutter profile
# build).
if [ $((SECONDS - t0)) -lt 4800 ]; then
  defines=()
  [ -f env.json ] && defines=(--dart-define-from-file=env.json)
  if build_apk profile-arm64 android-arm64; then
    mkdir -p dist/profile
    cp "$work/profile-arm64.apk" "dist/profile/ziyou-android-arm64-profile.apk"
    cat > dist/profile/README.txt << 'EOF'
Profile build (performance test version, NOT for users).
Flutter profile builds are debug-signed and use the package name with
".dev" (the same as the release APK while no release keystore is set).
If Android refuses to install it over the release APK, uninstall that first.
EOF
  fi
else
  note "profile arm64 APK skipped (time)"
fi
exit 0
