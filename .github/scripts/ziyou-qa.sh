#!/usr/bin/env bash
# QA run (called from `ziyou-ci.sh check-tests`, Linux runner):
#   1. download fonts for real-text screenshots
#   2. start the mock Xboard panel (tools/mock_xboard) on 127.0.0.1:8787
#      + the gift shop Worker (tools/giftshop, Node 22.5+) on 127.0.0.1:8788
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
gport=8788
python3 tools/mock_xboard/mock_xboard.py --host 127.0.0.1 --port "$port" --pay-after 0 --quiet \
  --gift-shop "http://127.0.0.1:$gport" > "$root/build/mock_xboard.out" 2>&1 &
mock_pid=$!
for i in $(seq 1 40); do
  curl -fs "http://127.0.0.1:$port/" > /dev/null && break
  sleep 0.5
done
curl -fs "http://127.0.0.1:$port/" > /dev/null || { echo "mock panel did not start"; cat "$root/build/mock_xboard.out"; }

# 第 11 轮：礼品卡商店 Worker（tools/giftshop/giftcard-shop.js）用 Node 跑起来（D1 = node:sqlite，Node 22.5+）。
# QA 用的 CLIENT_KEY：App 只有带了 CLIENT_KEY 才签名请求，商店 Worker 只认签名请求。
qa_client_key='ziyou-qa-client-key-0123456789'
gift_report="$root/build/qa_shots/qa-giftshop.md"
node_ok() { "$1" -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>22||(a===22&&b>=5)?0:1)' 2>/dev/null; }
node_bin=""
for n in "$(command -v node 2>/dev/null)" /opt/hostedtoolcache/node/*/x64/bin/node; do
  [ -n "$n" ] && [ -x "$n" ] && node_ok "$n" && { node_bin="$n"; break; }
done
if [ -z "$node_bin" ]; then
  ver=$(curl -fsSL --max-time 30 https://nodejs.org/dist/latest-v22.x/SHASUMS256.txt | grep -o 'node-v[0-9.]*-linux-x64.tar.xz' | head -n1)
  if [ -n "$ver" ] && curl -fsSL --retry 3 --max-time 180 -o "$RUNNER_TEMP/node.tar.xz" "https://nodejs.org/dist/latest-v22.x/$ver"; then
    mkdir -p "$RUNNER_TEMP/node22" && tar -xJf "$RUNNER_TEMP/node.tar.xz" -C "$RUNNER_TEMP/node22" --strip-components=1
    node_ok "$RUNNER_TEMP/node22/bin/node" && node_bin="$RUNNER_TEMP/node22/bin/node"
  fi
fi
gift_pid=""
{
  echo "# 礼品卡商店 Worker 测试"
  echo
  echo "node: ${node_bin:-NOT FOUND} $([ -n "$node_bin" ] && "$node_bin" --version)"
} > "$gift_report"
if [ -n "$node_bin" ]; then
  echo '## Worker 单元测试（tools/giftshop/test/giftshop.mjs）' >> "$gift_report"
  echo '```' >> "$gift_report"
  "$node_bin" --experimental-sqlite --no-warnings tools/giftshop/test/giftshop.mjs >> "$gift_report" 2>&1 \
    || echo "::warning::gift shop worker unit tests failed"
  echo '```' >> "$gift_report"
  CLIENT_KEY="$qa_client_key" GIFT_PORT="$gport" MOCK_URL="http://127.0.0.1:$port" MOCK_PY=tools/mock_xboard/mock_xboard.py \
    "$node_bin" --experimental-sqlite --no-warnings tools/giftshop/test/serve-giftshop.mjs > "$root/build/giftshop.out" 2>&1 &
  gift_pid=$!
  for i in $(seq 1 40); do
    curl -fs "http://127.0.0.1:$gport/__health" > /dev/null && break
    sleep 0.5
  done
  if curl -fs "http://127.0.0.1:$gport/__health" > /dev/null; then
    export QA_GIFT_URL="http://127.0.0.1:$gport"
    echo '## 端到端冒烟（tools/mock_xboard/gift_smoke.py：Mock 面板 + Mock 易支付 / BEpusdt + 真实 Worker）' >> "$gift_report"
    echo '```' >> "$gift_report"
    CLIENT_KEY="$qa_client_key" MOCK_URL="http://127.0.0.1:$port" GIFT_URL="$QA_GIFT_URL" \
      python3 tools/mock_xboard/gift_smoke.py >> "$gift_report" 2>&1 || echo "::warning::gift shop smoke test failed"
    echo '```' >> "$gift_report"
  else
    echo "gift shop server did not start" | tee -a "$gift_report"
    cat "$root/build/giftshop.out"
  fi
else
  echo "::warning::no Node >= 22.5 found: gift shop tests NOT run"
  echo "**没有找到 Node 22.5+：礼品卡测试没有跑**" >> "$gift_report"
fi

export QA_MOCK_PORT="$port" QA_FONTS_DIR="$fonts" QA_SHOTS_DIR="$root/build/qa_shots"
# Test key of the mock (32 bytes 0x42) - signs the mock's sites / node catalog.
# pages_test and flow_test share one mock panel and both reset it: run them one
# after the other (parallel runs wiped the flow user's session mid-test).
pub='IVL40Zt5HSRFMkLhXy6rbLfP+ntqXtMAl5YOBpiB2xI='
bash .github/scripts/ziyou-step.sh qa -- flutter test test/xboard_qa --update-goldens \
  --concurrency=1 --dart-define=SITES_PUBKEY="$pub" --dart-define=CLIENT_KEY="$qa_client_key" -r expanded
rc=$?

kill "$mock_pid" 2>/dev/null
[ -n "$gift_pid" ] && kill "$gift_pid" 2>/dev/null
cp "$root/build/giftshop.out" "$shots/giftshop.txt" 2>/dev/null
cp test/xboard_qa/shots/*.png "$shots/" 2>/dev/null
cp build/qa_shots/*.md "$shots/" 2>/dev/null
cp "$root/build/mock_xboard.out" "$shots/mock_xboard.txt" 2>/dev/null
python3 -m pip install -q pillow > /dev/null 2>&1 || pip install -q pillow > /dev/null 2>&1
python3 .github/scripts/ziyou-shots.py "$shots" || echo "contact sheets failed"
ls -la "$shots" | head -n 300
exit $rc
