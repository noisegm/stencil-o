#!/usr/bin/env bash
# Installs what a complete Ternfusion needs to build, on a machine that may be
# thrown away: without these it builds too, but on Linux it then opens no window
# and on a Mac `bterm ctl lua`, `canvas` and `browser draw` are missing.
# Usage: scripts/ternfusion-libraries.sh FOLDER   (FOLDER gets the Mac helpers' source)
# The versions are those in Ternfusion's term/linux-test.sh and native/live/README.md.
set -euo pipefail
folder=${1:?usage: scripts/ternfusion-libraries.sh FOLDER}
mkdir -p "$folder"
cd "$folder"

fetch() { # ADDRESS SHA256 FILE
  curl -fsSL -o "$3" "$1"
  echo "$2  $3" | shasum -a 256 -c -
}

if [[ $(uname) == Darwin ]]; then
  fetch https://github.com/luau-lang/luau/archive/refs/tags/0.751.tar.gz \
    d3646b335c301c2a178ebf4569d4e850941a98ae0a48c53e23d60ce002302112 luau.tar.gz
  mkdir luau && tar -xzf luau.tar.gz -C luau --strip-components 1
  cmake -S luau -B luau-build -DCMAKE_BUILD_TYPE=MinSizeRel -DLUAU_BUILD_TESTS=OFF
  cmake --build luau-build --target Luau.Repl.CLI -j 3
  exit 0
fi

sudo apt-get install -qy libwayland-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev \
  libxkbcommon-dev libxcb1-dev patch patchelf unzip
case $(uname -m) in
  x86_64) sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;;
  *) sum=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;;
esac
fetch "https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-$(uname -m)-release.zip" "$sum" wgpu.zip
unzip -q wgpu.zip 'include/webgpu/*.h' lib/libwgpu_native.so
sudo install -d /usr/local/include/webgpu
sudo install -m 644 include/webgpu/*.h /usr/local/include/webgpu/
sudo install -m 755 lib/libwgpu_native.so /usr/local/lib/
sudo ldconfig
# Debian keeps some kernel headers behind links, which Blood refuses.
while IFS= read -r -d '' link; do
  target=$(readlink -e "$link") || continue
  case $target in /usr/include/*) continue ;; esac
  sudo rm "$link"
  sudo cp -rL "$target" "$link"
done < <(find /usr/include -type l -print0)
