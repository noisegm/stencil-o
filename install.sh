#!/bin/sh
# Installs ready-made Stencil[O-] programs for the current user, without sudo.
#
#   curl -fsSL https://raw.githubusercontent.com/noisegm/stencil-o/main/install.sh | sh
#   curl -fsSL ... | sh -s -- ompulse blood-issues     install or update only these
#   curl -fsSL ... | sh -s -- --uninstall              remove what this installed
#
# Programs go to ~/.local/share/stencil-o, with links to them in ~/.local/bin.
# The Mac terminal goes to ~/Applications. Files from elsewhere are left alone.
# STENCIL_DOWNLOADS is the address of the archives, by default the latest release.
set -eu

all='blood-issues ompulse blood-microvm ternfusion'
downloads=${STENCIL_DOWNLOADS:-https://github.com/noisegm/stencil-o/releases/latest/download}
store=$HOME/.local/share/stencil-o
bin=$HOME/.local/bin
app=$HOME/Applications/Blood\ Terminal.app

say() { printf '%s\n' "$*"; }
die() { printf 'stencil-o: %s\n' "$*" >&2; exit 1; }

# "COMMAND FILE" for each command of a tool; FILE is inside the tool's folder.
commands() {
  case $1 in
    blood-issues) say 'checkout checkout'; say 'blood-issues checkout' ;;
    ompulse) say 'ompulse ompulse'; say 'code-index code-index' ;;
    blood-microvm) say 'microvm microvm'; say 'blood-microvm microvm' ;;
    # Its helpers keep and look stay beside it: `look` is also a system command.
    ternfusion) case $platform in macos-*) ;; *) say 'bterm bterm' ;; esac ;;
  esac
}

find_platform() {
  case "$(uname -s) $(uname -m)" in
    'Darwin arm64')
      platform=macos-arm64
      [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || die 'macOS 15 or later is needed.' ;;
    'Linux x86_64') platform=linux-x86_64 ;;
    'Linux aarch64' | 'Linux arm64') platform=linux-arm64 ;;
    *) die "there are no ready-made programs for $(uname -s) $(uname -m). They exist for Apple Silicon Macs and for Linux on x86-64 and ARM64." ;;
  esac
}

fetch() { # NAME FILE
  if command -v curl >/dev/null; then curl -fsSL -o "$2" "$downloads/$1"
  elif command -v wget >/dev/null; then wget -qO "$2" "$downloads/$1"
  else die 'curl or wget is needed.'; fi || die "could not download $downloads/$1"
}

check_sum() { # NAME FILE
  want=$(awk -v name="$1" '$2 == name { print $1 }' "$work/SHA256SUMS")
  [ -n "$want" ] || die "$1 is not in the release's SHA256SUMS."
  if command -v sha256sum >/dev/null; then got=$(sha256sum "$2"); else got=$(shasum -a 256 "$2"); fi
  [ "${got%% *}" = "$want" ] || die "$1 does not match its checksum. Nothing of it was installed."
}

# True for a link that this script made.
ours() {
  [ -L "$1" ] || return 1
  case $(readlink "$1") in "$store"/*) ;; *) return 1 ;; esac
}

# Runs a new program once, so that one that cannot start never replaces one that can.
try() {
  code=0
  "$1" --help >"$work/try" 2>&1 || code=$?
  if [ "$code" -eq 0 ]; then return; fi
  tail -n 5 "$work/try" >&2
  # 132: stopped by the signal for an instruction that the processor does not know.
  if [ "$code" -eq 132 ]; then die "${1##*/} needs a newer processor than this one. See the README for building it from source."; fi
  missing=
  if command -v ldd >/dev/null; then missing=$(ldd "$1" 2>/dev/null | awk '/not found/ { print $1 }' | tr '\n' ' '); fi
  die "${1##*/} does not start on this computer.${missing:+ Install these libraries first: $missing}"
}

install_tool() {
  tool=$1
  if [ "$tool $platform" = 'blood-microvm linux-arm64' ]; then
    if [ -n "$chosen" ]; then die 'blood-microvm needs an Apple Silicon Mac or x86-64 Linux.'; fi
    say "Skipped blood-microvm: it needs an Apple Silicon Mac or x86-64 Linux."
    return
  fi
  # Look for what is in the way before downloading anything.
  commands "$tool" | while read -r name _; do
    if [ -e "$bin/$name" ] || [ -L "$bin/$name" ]; then
      ours "$bin/$name" || die "$bin/$name is already there and is not from this installer. Move it away, then run this again."
    fi
  done
  new=$work/$tool
  mac_app=
  if [ "$tool $platform" = 'ternfusion macos-arm64' ]; then
    mac_app=$new/Blood\ Terminal.app
    if [ -e "$app" ] && [ ! -d "$store/ternfusion" ]; then
      die "$app is already there and is not from this installer. Move it away, then run this again."
    fi
  fi

  say "Downloading $tool"
  archive=$tool-$platform.tar.gz
  fetch "$archive" "$work/$archive"
  check_sum "$archive" "$work/$archive"
  tar -xzf "$work/$archive" -C "$work"
  if [ -n "$mac_app" ]; then
    try "$mac_app/Contents/MacOS/bterm"
  else
    commands "$tool" | while read -r _ file; do try "$new/$file"; done
  fi

  # Renaming whole folders leaves programs that are running alone.
  mkdir -p "$bin"
  if [ -n "$mac_app" ]; then
    mkdir -p "$HOME/Applications"
    if [ -e "$app" ]; then mv "$app" "$work/old.app"; fi
    mv "$mac_app" "$app"
  fi
  if [ -e "$store/$tool" ]; then mv "$store/$tool" "$work/$tool.old"; fi
  mv "$new" "$store/$tool"
  commands "$tool" | while read -r name file; do ln -sf "$store/$tool/$file" "$bin/$name"; done
  if [ -n "$mac_app" ]; then say "Installed $app"
  else say "Installed $tool: $(commands "$tool" | awk '{ printf "%s%s", sep, $1; sep = ", " }')"; fi
  hint "$tool"
}

# What the tool still needs on this computer.
hint() {
  case $1 in
    blood-issues)
      version=$(git version 2>/dev/null | awk '{ print $3 }')
      if ! printf '%s\n' "$version" | awk -F. '{ exit !($1 > 2 || ($1 == 2 && $2 >= 50)) }'; then
        say "  It needs Git 2.50 or later; this computer has ${version:-none}."
      fi ;;
    ompulse) say '  Start it in a project folder with: ompulse chat' ;;
    blood-microvm)
      if [ "$platform" = macos-arm64 ]; then say '  Get its Linux kernel once with: microvm kernel'
      else say '  It needs QEMU, KVM and a Linux kernel file. See https://github.com/noisegm/blood-microvm'; fi ;;
  esac
}

uninstall_tool() {
  tool=$1
  if [ ! -d "$store/$tool" ]; then say "$tool is not installed."; return; fi
  commands "$tool" | while read -r name _; do
    if ours "$bin/$name"; then rm "$bin/$name"; fi
  done
  if [ "$tool $platform" = 'ternfusion macos-arm64' ]; then rm -rf "$app"; fi
  rm -rf "${store:?}/$tool"
  say "Removed $tool. Its settings and saved work are still there."
}

main() {
  action=install_tool
  chosen=
  for word in "$@"; do
    case $word in
      --uninstall) action=uninstall_tool ;;
      blood-issues | ompulse | blood-microvm | ternfusion) chosen="$chosen $word" ;;
      *) die "unknown word: $word. Use any of: $all, or --uninstall." ;;
    esac
  done
  find_platform
  mkdir -p "$store"
  work=$(mktemp -d "$store/.work.XXXXXX")
  trap 'rm -rf "$work"; rmdir "$store" 2>/dev/null || true' EXIT
  trap 'exit 1' HUP INT TERM
  if [ "$action" = install_tool ]; then fetch SHA256SUMS "$work/SHA256SUMS"; fi
  failed=
  # Each tool stands alone: one that cannot be installed does not stop the others.
  for each in ${chosen:-$all}; do
    # Not `( … ) || …`: a shell ignores errors inside that.
    set +e
    (set -e; trap - EXIT; "$action" "$each")
    code=$?
    set -e
    if [ "$code" -ne 0 ]; then failed="$failed $each"; fi
  done
  if [ "$action" = install_tool ]; then
    case :$PATH: in
      *:"$bin":*) ;;
      *)
        say ''
        say 'These commands are not on your PATH yet. Add this line to ~/.zshrc or ~/.bashrc, then open a new terminal:'
        # shellcheck disable=SC2016 # the profile expands this, not we
        say '  export PATH="$HOME/.local/bin:$PATH"' ;;
    esac
  fi
  if [ -n "$failed" ]; then die "not done:$failed"; fi
}

# The whole script has arrived once this line runs.
main "$@"
