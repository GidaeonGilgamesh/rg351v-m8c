#!/bin/bash
set -e

m8_path=ports/M8
if [ -d "/roms2/$m8_path" ]; then
  m8_root="/roms2/$m8_path"
else
  m8_root="/roms/$m8_path"
fi

tty=/dev/tty1
sudo chmod 666 "$tty"
exec > >(tee "$tty") 2>&1
printf '\033[32mInstalling current m8c build dependencies...\033[0m\n'

sudo apt-get update --assume-yes
# ArkOS does not currently provide SDL3. libsdl2-dev pulls in the platform's
# display/audio development dependencies that SDL3 will detect when built.
sudo apt-get install --assume-yes \
  build-essential cmake git pkg-config curl ca-certificates

# ArkOS removes many headers from its image but leaves the corresponding
# packages marked installed. --reinstall is therefore required on the first
# run; the header checks avoid downloading them again on later runs.
if [ ! -f /usr/include/stdio.h ] || [ ! -f /usr/include/alsa/asoundlib.h ] || \
   [ ! -f /usr/include/libdrm/drm.h ] || ! pkg-config --exists gbm; then
  sudo apt-get install --reinstall --assume-yes \
    libc6-dev linux-libc-dev libserialport-dev libsdl2-dev \
    libasound2-dev libpulse-dev libudev-dev \
    libdrm-dev libgbm-dev libegl1-mesa-dev
fi

SDL_VERSION=3.2.30
CMAKE_VERSION=3.31.8
prefix="$m8_root/.local"
work="$m8_root/.build"
archive="$work/SDL-$SDL_VERSION.tar.gz"
tools="$m8_root/.tools"

mkdir -p "$work" "$prefix" "$tools"

# Final RG351V ArkOS ships CMake 3.13.4, while SDL3 requires 3.16+. Keep a
# newer CMake inside the port rather than replacing ArkOS's system package.
if cmake --version | head -n1 | grep -Eq 'cmake version (3\.(1[6-9]|[2-9][0-9])|[4-9]\.)'; then
  CMAKE=cmake
else
  cmake_root="$tools/cmake-$CMAKE_VERSION-linux-aarch64"
  cmake_archive="$work/cmake-$CMAKE_VERSION-linux-aarch64.tar.gz"
  if [ ! -x "$cmake_root/bin/cmake" ]; then
    if [ "$(uname -m)" != aarch64 ]; then
      echo "Unsupported architecture for bundled CMake: $(uname -m)"
      exit 1
    fi
    printf 'Installing private CMake %s...\n' "$CMAKE_VERSION"
    curl --fail --location --retry 3 \
      "https://github.com/Kitware/CMake/releases/download/v$CMAKE_VERSION/cmake-$CMAKE_VERSION-linux-aarch64.tar.gz" \
      --output "$cmake_archive"
    rm -rf "$cmake_root"
    tar -xzf "$cmake_archive" -C "$tools"
  fi
  CMAKE="$cmake_root/bin/cmake"
fi

"$CMAKE" --version
if [ ! -f "$prefix/lib/pkgconfig/sdl3.pc" ]; then
  printf 'Building SDL %s (this can take several minutes)...\n' "$SDL_VERSION"
  curl --fail --location --retry 3 \
    "https://github.com/libsdl-org/SDL/releases/download/release-$SDL_VERSION/SDL3-$SDL_VERSION.tar.gz" \
    --output "$archive"
  rm -rf "$work/SDL3-$SDL_VERSION" "$work/sdl-build"
  tar -xzf "$archive" -C "$work"
  "$CMAKE" -S "$work/SDL3-$SDL_VERSION" -B "$work/sdl-build" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$prefix" \
    -DSDL_INSTALL=ON \
    -DSDL_SHARED=OFF \
    -DSDL_STATIC=ON \
    -DSDL_GPU=OFF \
    -DSDL_VULKAN=OFF \
    -DSDL_RENDER_VULKAN=OFF \
    -DSDL_X11=OFF \
    -DSDL_WAYLAND=OFF \
    -DSDL_UNIX_CONSOLE_BUILD=ON \
    -DSDL_IBUS=OFF \
    -DSDL_DBUS=OFF \
    -DSDL_CAMERA=OFF \
    -DSDL_DIALOG=OFF \
    -DSDL_HAPTIC=OFF \
    -DSDL_SENSOR=OFF \
    -DSDL_TEST_LIBRARY=OFF
  "$CMAKE" --build "$work/sdl-build" --parallel "$(nproc)"
  "$CMAKE" --install "$work/sdl-build"
fi

if [ ! -f "$prefix/lib/pkgconfig/sdl3.pc" ]; then
  echo "SDL3 installation failed: $prefix/lib/pkgconfig/sdl3.pc was not created."
  exit 1
fi

printf '\033[32mBuild tools are ready. Run _build_m8c next.\033[0m\n'
sleep 3
printf '\033c' > "$tty"
