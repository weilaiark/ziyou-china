#!/usr/bin/env bash
# QA run (called from `ziyou-ci.sh check-tests`, Linux runner):
#   1. download fonts for real-text screenshots
#   2. start the mock Xboard panel (tools/mock_xboard) on 127.0.0.1:8787
#   3. flutter test test/xboard_qa --update-goldens  (pages + full flow)
#   4. collect screenshots / reports into $RUNNER_TEMP/ziyou-logs/shots
#      (published by ziyou-report.sh to the ziyou-qa-shots branch)
# Exit code = flutter test result.
set -u
root="$(pwd)"
logs="$RUNNER_TEMP/ziyou-logs"
shots="$logs/shots"
mkdir -p "$shots"
fonts="$root/build/qa_fonts"
mkdir -p "$fonts" "$root/build/qa_shots"

dl() {
  [ -s "$fonts/$2" ] && return 0
  curl -fsSL --retry 3 --max-time 120 -o "$fonts/$2" "$1" || { echo "font download failed: $2"; rm -f "$fonts/$2"; }
}
noto=https://raw.githubusercontent.com/notofonts/notofonts.github.io/main/fonts
dl "$noto/NotoSans/hinted/ttf/NotoSans-Regular.ttf" NotoSans-Regular.ttf
dl "$noto/NotoSans/hinted/ttf/NotoSans-Bold.ttf" NotoSans-Bold.ttf
dl "$noto/NotoSansArabic/hinted/ttf/NotoSansArabic-Regular.ttf" NotoSansArabic-Regular.ttf
dl "$noto/NotoSansArabic/hinted/ttf/NotoSansArabic-Bold.ttf" NotoSansArabic-Bold.ttf
cjk=https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/SubsetOTF/SC
dl "$cjk/NotoSansSC-Regular.otf" NotoSansSC-Regular.otf
dl "$cjk/NotoSansSC-Bold.otf" NotoSansSC-Bold.otf
dl https://raw.githubusercontent.com/google/fonts/main/ofl/notocoloremoji/NotoColorEmoji-Regular.ttf NotoColorEmoji-Regular.ttf
icons="$(dirname "$(command -v flutter)")/cache/artifacts/material_fonts/MaterialIcons-Regular.otf"
[ -f "$icons" ] && cp "$icons" "$fonts/" || echo "MaterialIcons font not found at $icons"
ls -la "$fonts"

port=8787
python3 tools/mock_xboard/mock_xboard.py --host 127.0.0.1 --port "$port" --pay-after 0 --quiet > "$root/build/mock_xboard.out" 2>&1 &
mock_pid=$!
for i in $(seq 1 40); do
  curl -fs "http://127.0.0.1:$port/" > /dev/null && break
  sleep 0.5
done
curl -fs "http://127.0.0.1:$port/" > /dev/null || { echo "mock panel did not start"; cat "$root/build/mock_xboard.out"; }

export QA_MOCK_PORT="$port" QA_FONTS_DIR="$fonts" QA_SHOTS_DIR="$root/build/qa_shots"
# Test key of the mock (32 bytes 0x42) - signs the mock's sites / node catalog.
# pages_test and flow_test share one mock panel and both reset it: run them one
# after the other (parallel runs wiped the flow user's session mid-test).
pub='IVL40Zt5HSRFMkLhXy6rbLfP+ntqXtMAl5YOBpiB2xI='
bash .github/scripts/ziyou-step.sh qa -- flutter test test/xboard_qa --update-goldens \
  --concurrency=1 --dart-define=SITES_PUBKEY="$pub" -r expanded
rc=$?

kill "$mock_pid" 2>/dev/null
cp test/xboard_qa/shots/*.png "$shots/" 2>/dev/null
cp build/qa_shots/*.md "$shots/" 2>/dev/null
cp "$root/build/mock_xboard.out" "$shots/mock_xboard.txt" 2>/dev/null
python3 -m pip install -q pillow > /dev/null 2>&1 || pip install -q pillow > /dev/null 2>&1
python3 .github/scripts/ziyou-shots.py "$shots" || echo "contact sheets failed"
ls -la "$shots" | head -n 300
exit $rc
