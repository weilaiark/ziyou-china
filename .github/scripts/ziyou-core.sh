#!/usr/bin/env bash
# Real connection test (Paul 2026-12-31: 在测试机上搭建测试节点，检查连接和流量).
#   build-bg : called from `ziyou-ci.sh check-deps`; builds the pinned Concord
#              core (concord/ submodule = the core the app ships) in the
#              background while analyze / widget tests run.
#   test     : called from `ziyou-ci.sh check-tests`; waits for that build
#              (falls back to the official Concord release binary, checksum
#              verified, if the build fails or runs out of time), downloads the
#              official sing-box + Xray servers (checksum verified) and runs
#              .github/scripts/ziyou-core.py. Report: shots/qa-core.md.
set -u
phase="${1:-}"
tmp="${RUNNER_TEMP:-/tmp}"
work="$tmp/core-test"
mkdir -p "$work"
blog="$work/concord-build.log"

# Official server binaries, pinned. SHA-256 = GitHub's asset digest / the
# project's own checksum file (checked 2026-12-31).
SB_VER=1.14.12
SB_URL="https://github.com/SagerNet/sing-box/releases/download/v$SB_VER/sing-box-$SB_VER-linux-amd64.tar.gz"
SB_SHA=46c37c49897680f296d2af2b142ddc02fce6f9db139ffbf51b61389f6c22be2a
XR_VER=26.12.22
XR_URL="https://github.com/XTLS/Xray-core/releases/download/v$XR_VER/Xray-linux-64.zip"
XR_SHA=70d9c5eaee8950b117c1a00ee118ae1e65d3bfd4217c7447a4b37b0cb9d7d34e
# Fallback core: official Concord release (newer than the pinned commit).
CC_VER='v0.1.1+3'
CC_URL='https://github.com/concord-net/concord/releases/download/v0.1.1%2B3/concord-v0.1.1.3-x86_64-unknown-linux-gnu'
CC_SHA=99494c8e2e63b7ffae1751477dd5ea1575e3290777be8824089998cd4cac9369

fetch() { # url sha out
  curl -fsSL --retry 3 --max-time 300 -o "$3" "$1" || return 1
  echo "$2  $3" | sha256sum -c - || { rm -f "$3"; return 1; }
}

case "$phase" in
  build-bg)
    date +%s > "$work/job-start"
    if [ ! -f concord/Cargo.toml ]; then
      echo "no concord submodule" > "$blog"
      echo fail > "$work/concord-build.status"
      exit 0
    fi
    # Same CA bundle the app builds embed (the `ca` phase of the build jobs).
    if [ ! -s concord/assets/ca-certificates.crt ] && [ -n "${CA_BUNDLE:-}" ]; then
      fetch "https://curl.se/ca/$CA_BUNDLE" "$CA_BUNDLE_SHA256" concord/assets/ca-certificates.crt ||
        echo "CA bundle download failed: TLS checks of real sites may fail in the pinned build"
    fi
    (
      cd concord || exit 1
      export RUSTUP_TOOLCHAIN=1.100.0   # only the host target, not the 9 in rust-toolchain.toml
      # Same code, faster CI build: no fat LTO / single codegen unit.
      export CARGO_PROFILE_RELEASE_LTO=false CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16
      export CARGO_TERM_COLOR=never
      rustup toolchain install 1.100.0 --profile minimal &&
        nice -n 5 cargo build --release -p concord-desktop --locked &&
        cp target/release/concord "$work/concord-pinned" &&
        echo ok > "$work/concord-build.status" || echo fail > "$work/concord-build.status"
    ) > "$blog" 2>&1 &
    echo "concord build started in background (log: $blog)"
    exit 0
    ;;
  test)
    start=$(cat "$work/job-start" 2>/dev/null || date +%s)
    # The check job has 45 minutes; leave room for the test + report.
    deadline=$((start + 30 * 60))
    while [ ! -f "$work/concord-build.status" ] && [ "$(date +%s)" -lt "$deadline" ]; do
      sleep 15
    done
    kind=""
    if [ "$(cat "$work/concord-build.status" 2>/dev/null)" = ok ] && [ -x "$work/concord-pinned" ]; then
      bin="$work/concord-pinned"
      kind="pinned build of concord@$(git -C concord rev-parse --short HEAD 2>/dev/null) (the app's core)"
    else
      echo "pinned Concord build not ready ($(cat "$work/concord-build.status" 2>/dev/null || echo timeout)); using release $CC_VER"
      tail -n 60 "$blog" 2>/dev/null
      bin="$work/concord-release"
      fetch "$CC_URL" "$CC_SHA" "$bin" && chmod +x "$bin" || { echo "concord release download failed"; exit 1; }
      kind="official release $CC_VER (pinned build: $(cat "$work/concord-build.status" 2>/dev/null || echo 'not finished in time'))"
    fi
    tail -n 30 "$blog" > "$work/concord-build-tail.txt" 2>/dev/null
    fetch "$SB_URL" "$SB_SHA" "$work/sb.tgz" || { echo "sing-box download failed"; exit 1; }
    tar xzf "$work/sb.tgz" -C "$work" --strip-components=1 "sing-box-$SB_VER-linux-amd64/sing-box"
    xr=""
    if fetch "$XR_URL" "$XR_SHA" "$work/xray.zip"; then
      (cd "$work" && unzip -o -q xray.zip xray) && xr="$work/xray"
    fi
    shots="$tmp/ziyou-logs/shots"
    mkdir -p "$shots"
    cp "$blog" "$shots/core-concord-build.txt" 2>/dev/null
    CONCORD_BIN="$bin" CONCORD_KIND="$kind" SINGBOX_BIN="$work/sing-box" SINGBOX_VERSION="$SB_VER" \
      XRAY_BIN="$xr" XRAY_VERSION="$XR_VER" CORE_WORK="$work" SHOTS_DIR="$shots" \
      python3 .github/scripts/ziyou-core.py
    ;;
  *)
    echo "usage: ziyou-core.sh build-bg|test"
    exit 2
    ;;
esac
