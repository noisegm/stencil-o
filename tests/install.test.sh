#!/usr/bin/env bash
# Tests install.sh with small stand-in programs, in a home folder of its own.
# Usage: tests/install.test.sh [SHELL]   (SHELL runs install.sh, by default sh)
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
shell=${1:-sh}
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
export HOME=$temp/home STENCIL_DOWNLOADS=file://$temp/release
case "$(uname -s) $(uname -m)" in
  'Darwin arm64') platform=macos-arm64 ;;
  'Linux x86_64') platform=linux-x86_64 ;;
  *) platform=linux-arm64 ;;
esac
bin=$HOME/.local/bin
store=$HOME/.local/share/stencil-o
app="$HOME/Applications/Blood Terminal.app"

program() { # FILE TEXT [EXIT]
  mkdir -p "$(dirname "$1")"
  printf '#!/bin/sh\necho "%s"\nexit %s\n' "$2" "${3:-0}" >"$1"
  chmod +x "$1"
}
sums() { (cd "$temp/release" && shasum -a 256 ./*.tar.gz | sed 's| \./| |' >SHA256SUMS); }
release() { # VERSION: stand-ins for all four tools
  rm -rf "$temp/pack" "$temp/release"
  mkdir -p "$temp/release"
  program "$temp/pack/blood-issues/checkout" "checkout $1"
  program "$temp/pack/ompulse/ompulse" "ompulse $1"
  program "$temp/pack/ompulse/code-index" "code-index $1"
  program "$temp/pack/blood-microvm/microvm" "microvm $1"
  if [[ $platform == macos-arm64 ]]; then program "$temp/pack/ternfusion/Blood Terminal.app/Contents/MacOS/bterm" "bterm $1"
  else program "$temp/pack/ternfusion/bterm" "bterm $1"; fi
  for tool in blood-issues ompulse blood-microvm ternfusion; do
    tar -czf "$temp/release/$tool-$platform.tar.gz" -C "$temp/pack" "$tool"
  done
  sums
}
run() { "$shell" "$here/install.sh" "$@" >"$temp/out" 2>&1; }
fails() { if run "$@"; then echo "should have failed: $*"; cat "$temp/out"; exit 1; fi; }
said() { grep -qF -- "$1" "$temp/out" || { echo "did not say: $1"; cat "$temp/out"; exit 1; }; }
is() { [[ "$("$1")" == "$2" ]] || { echo "$1 is not $2"; exit 1; }; }
gone() { for f in "$@"; do if [[ -e $f || -L $f ]]; then echo "still there: $f"; exit 1; fi; done; }
ok() { echo "ok - $1"; }

release 1
run || { cat "$temp/out"; exit 1; }
is "$bin/checkout" 'checkout 1'; is "$bin/blood-issues" 'checkout 1'
is "$bin/ompulse" 'ompulse 1'; is "$bin/code-index" 'code-index 1'
if [[ $platform == macos-arm64 ]]; then is "$app/Contents/MacOS/bterm" 'bterm 1'; else is "$bin/bterm" 'bterm 1'; fi
if [[ $platform == linux-arm64 ]]; then said 'Skipped blood-microvm'; gone "$bin/microvm"; else is "$bin/microvm" 'microvm 1'; fi
said 'not on your PATH yet'
gone "$store"/.work.*
ok 'installs every tool for this computer'

release 2
PATH=$bin:$PATH run ompulse ternfusion
is "$bin/ompulse" 'ompulse 2'; is "$bin/checkout" 'checkout 1'
if [[ $platform == macos-arm64 ]]; then is "$app/Contents/MacOS/bterm" 'bterm 2'; fi
if grep -q 'PATH yet' "$temp/out"; then echo 'PATH hint although it is set'; exit 1; fi
ok 'updates only the tools named'

release 3
echo changed >>"$temp/release/ompulse-$platform.tar.gz"
fails ompulse blood-issues
said 'does not match its checksum'; said 'not done: ompulse'
is "$bin/ompulse" 'ompulse 2'; is "$bin/checkout" 'checkout 3'
ok 'a changed archive is refused and the other tool still installs'

release 4
program "$temp/pack/ompulse/code-index" 'libexample.so: cannot open' 127
tar -czf "$temp/release/ompulse-$platform.tar.gz" -C "$temp/pack" ompulse; sums
fails ompulse
said 'libexample.so: cannot open'; said 'code-index does not start on this computer'
is "$bin/ompulse" 'ompulse 2'; is "$bin/code-index" 'code-index 2'
printf '#!/bin/sh\nkill -ILL $$\n' >"$temp/pack/ompulse/code-index"
tar -czf "$temp/release/ompulse-$platform.tar.gz" -C "$temp/pack" ompulse; sums
fails ompulse
said 'needs a newer processor'; is "$bin/ompulse" 'ompulse 2'
ok 'a program that cannot start does not replace one that can'

rm "$temp/release/blood-issues-$platform.tar.gz"
fails blood-issues
said 'could not download'; is "$bin/checkout" 'checkout 3'
ok 'a missing archive changes nothing'

fails everything
said 'unknown word: everything'
ok 'an unknown word is refused'

run --uninstall ompulse
gone "$bin/ompulse" "$bin/code-index" "$store/ompulse"; is "$bin/checkout" 'checkout 3'
ok 'uninstalls one tool'

release 5
program "$bin/ompulse" 'mine'
fails ompulse
said 'is not from this installer'; is "$bin/ompulse" mine; gone "$bin/code-index" "$store/ompulse"
ok 'leaves a command from elsewhere alone'

rm "$bin/checkout"; program "$bin/checkout" 'mine too'
run --uninstall
is "$bin/ompulse" mine; is "$bin/checkout" 'mine too'
gone "$bin/blood-issues" "$bin/microvm" "$bin/bterm" "$app" "$store"
ok 'uninstalls everything it made and nothing else'

if [[ $platform == macos-arm64 ]]; then
  program "$app/Contents/MacOS/bterm" 'my app'
  fails ternfusion
  is "$app/Contents/MacOS/bterm" 'my app'
  run --uninstall
  is "$app/Contents/MacOS/bterm" 'my app'
  ok 'leaves an app from elsewhere alone'
fi
