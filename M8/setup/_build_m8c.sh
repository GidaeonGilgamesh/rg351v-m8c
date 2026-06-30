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

prefix="$m8_root/.local"
export PKG_CONFIG_PATH="$prefix/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export LD_LIBRARY_PATH="$prefix/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

if ! pkg-config --exists 'sdl3 >= 3.2.0'; then
  echo 'SDL3 is missing. Run _setup_build_tools first.'
  sleep 5
  exit 1
fi

echo 'Building m8c...'
make -C "$m8_root/_m8c" clean
# SDL is static because the SD2 filesystem cannot create the soname symlinks
# needed by a shared library. Ask pkg-config for its private link dependencies.
make -C "$m8_root/_m8c" -j"$(nproc)" \
  INCLUDES="$(pkg-config --static --libs sdl3 libserialport)"
echo 'm8c build finished.'
sleep 3
printf '\033c' > "$tty"
