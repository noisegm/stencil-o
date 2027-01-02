#!/usr/bin/env bash
# Builds one tool at its commit in versions.txt and packs it for install.sh.
# Usage: scripts/build-tool.sh blood-issues|ompulse|blood-microvm|ternfusion
# Needs Blood 0.0.30 as `blood` or BLOOD_30, and what the tool's README lists.
set -euo pipefail
cd "$(dirname "$0")/.."
tool=${1:?usage: scripts/build-tool.sh TOOL}
commit=$(awk -v tool="$tool" '$1 == tool { print $2 }' versions.txt)
[[ -n $commit ]] || { echo "$tool is not in versions.txt" >&2; exit 1; }
case "$(uname -s) $(uname -m)" in
  'Darwin arm64') platform=macos-arm64 ;;
  'Linux x86_64') platform=linux-x86_64 ;;
  'Linux aarch64') platform=linux-arm64 ;;
  *) echo "no builds for $(uname -s) $(uname -m)" >&2; exit 1 ;;
esac

# Fetches commits or tags of a public GitHub repository, without their history.
fetch() { # FOLDER OWNER/REPOSITORY REVISION...
  git init -q "$1"
  git -C "$1" fetch -q --depth 1 "https://github.com/$2.git" "${@:3}"
}

source=build/$tool
pack=build/pack/$tool
rm -rf "$source" "$pack"
mkdir -p "$pack" dist
fetch "$source" "noisegm/$tool" "$commit"
git -C "$source" checkout -q --detach "$commit"
if [[ $tool == ternfusion ]]; then
  # The terminal is a set of changes to the one in Blood 0.0.23.
  fetch "$source/.deps/blood" anomalyco/blood v0.0.30 v0.0.23
  # LUAU is the folder that ternfusion-libraries.sh filled.
  if [[ $platform == macos-* && -n ${LUAU:-} ]]; then
    export BLOOD_LIVE_BIN=$LUAU/live
    bash "$source/tools/term/native/live/build.sh" "$LUAU/luau" "$LUAU/luau-build" "$BLOOD_LIVE_BIN"
  fi
fi
bash "$source/build.sh"

case $tool-$platform in
  blood-issues-*) cp "$source/out/checkout" "$pack/" ;;
  ompulse-*) cp "$source"/out/{ompulse,code-index,README.md} "$pack/" ;;
  blood-microvm-*) cp "$source/out/microvm" "$pack/" ;;
  ternfusion-macos-*) cp -R "$source/tools/term/build/Blood Terminal.app" "$pack/" ;;
  ternfusion-*)
    cp -R "$source/tools/term/build/app/." "$pack/"
    # No distribution has wgpu-native, so it goes beside the terminal.
    cp /usr/local/lib/libwgpu_native.so "$pack/"
    # shellcheck disable=SC2016 # the system's loader expands $ORIGIN
    patchelf --set-rpath '$ORIGIN' "$pack/bterm" ;;
esac
for terms in LICENSE NOTICE licenses; do
  if [[ -e $source/$terms ]]; then cp -R "$source/$terms" "$pack/"; fi
done
if [[ -e $pack/libwgpu_native.so ]]; then cp licenses/wgpu-native.txt "$pack/licenses/"; fi
echo "Built from https://github.com/noisegm/$tool/tree/$commit" >"$pack/SOURCE.txt"
# COPYFILE_DISABLE keeps the Mac's tar from adding its ._ files.
COPYFILE_DISABLE=1 tar -czf "dist/$tool-$platform.tar.gz" -C build/pack "$tool"
echo "Packed dist/$tool-$platform.tar.gz"
