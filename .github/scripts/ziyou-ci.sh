#!/usr/bin/env bash
# All build commands of brand-build.yml live here, so they can change
# without editing the workflow file.
# usage: bash .github/scripts/ziyou-ci.sh <phase>
# env (from the matrix): PLATFORM, ARCH

phase="$1"
step() { bash .github/scripts/ziyou-step.sh "$@"; }

case "$phase" in
  check-deps)
    # Real connection test: start building the app's Concord core now, it
    # runs in the background during analyze / tests (see ziyou-core.sh).
    bash .github/scripts/ziyou-core.sh build-bg
    step deps -- flutter pub get
    ;;
  check-analyze)
    yq -i '.hooks.user_defines.setup.build_assets = false | .hooks.user_defines.native.build_assets = false' pubspec.yaml
    step analyze -- flutter analyze --no-fatal-infos --no-fatal-warnings
    ;;
  check-tests)
    step tests -- bash -c '
      fail=0
      for t in test/xboard_*_test.dart; do
        echo "=== $t"
        dart --packages=.dart_tool/package_config.json "$t" || { echo "FAILED: $t"; fail=1; }
      done
      exit $fail'
    rc=$?
    # Widget / screenshot / flow tests against the mock panel. Their result is
    # in the report (qa step) but doesn't block the builds.
    bash .github/scripts/ziyou-qa.sh || echo "::warning::QA tests reported problems, see the build report"
    # Real connection test: official sing-box / Xray servers as test nodes,
    # the app's Concord core with the profile our code builds (report:
    # qa-core.md). Reported, doesn't block the builds.
    step core -- bash .github/scripts/ziyou-core.sh test ||
      echo "::warning::core connection test reported problems, see the build report"
    exit $rc
    ;;
  signing)
    if [ "${PLATFORM:-}" = "android" ] && [ -n "${KEYSTORE_BASE64:-}" ]; then
      printf '%s' "$KEYSTORE_BASE64" | base64 --decode > android/app/keystore.jks
      chmod 600 android/app/keystore.jks
      {
        printf 'keyAlias=%s\n' "$SIGNING_KEY_ALIAS"
        printf 'storePassword=%s\n' "$SIGNING_STORE_PASSWORD"
        printf 'keyPassword=%s\n' "$SIGNING_KEY_PASSWORD"
      } >> android/local.properties
      echo "release signing configured"
    else
      echo "no release keystore: debug signing"
    fi
    ;;
  windows-tools)
    if [ "${PLATFORM:-}" = "windows" ]; then
      git config --global core.longpaths true
      choco install nasm --no-progress -y > /dev/null
      echo 'C:\Program Files\NASM' >> "$GITHUB_PATH"
      echo 'LIBCLANG_PATH=C:\Program Files\LLVM\bin' >> "$GITHUB_ENV"
    fi
    ;;
  macos-tools)
    if [ "${PLATFORM:-}" = "macos" ]; then
      sudo xcode-select -s /Applications/Xcode_26.3.app || sudo xcode-select -s /Applications/Xcode_26.2.app
      xcodebuild -version
    fi
    ;;
  deps)
    flutter --version
    step deps -- flutter pub get
    if [ "${PLATFORM:-}" = "macos" ] && [ "${ARCH:-}" = "amd64" ]; then
      plutil -replace FLTEnableImpeller -bool NO macos/Runner/Info.plist
    fi
    ;;
  ca)
    bundle=concord/assets/ca-certificates.crt
    curl -fsSL --retry 3 -o "$bundle" "https://curl.se/ca/$CA_BUNDLE"
    echo "$CA_BUNDLE_SHA256  $bundle" | sha256sum -c -
    ;;
  geo)
    base=https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest
    for f in geoip.metadb:GEOIP.metadb geosite.dat:GEOSITE.dat; do
      src=${f%%:*}
      dst=assets/data/${f##*:}
      [ -f "$dst" ] || { echo "no bundled $dst, skip"; continue; }
      if curl -fsSL --retry 3 -o "$dst.new" "$base/$src" && [ "$(wc -c < "$dst.new")" -gt 1000000 ]; then
        mv "$dst.new" "$dst"
      else
        echo "keep bundled $dst"
        rm -f "$dst.new"
      fi
    done
    exit 0
    ;;
  package)
    args=()
    case "${PLATFORM:-}" in
      android) args=(--arch arm64) ;;
      macos) args=(--arch "${ARCH:-arm64}") ;;
    esac
    step package -- dart tool/package.dart "$PLATFORM" "${args[@]}" --env stable -v
    rc=$?
    # Smoothness test on an Android emulator (report: perf section). Never
    # fails the build.
    if [ "$rc" = 0 ] && [ "${PLATFORM:-}" = "android" ]; then
      step perf -- timeout 100m bash .github/scripts/ziyou-perf.sh ||
        echo "::warning::smoothness test reported problems, see the build report"
    fi
    exit $rc
    ;;
  *)
    echo "unknown phase $phase"
    exit 2
    ;;
esac
