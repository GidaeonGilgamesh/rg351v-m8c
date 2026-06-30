#!/bin/bash
set -e

governor="${1:-powersave}"
audio_mode="${2:-alsa}"
m8_root="$(cd "$(dirname "$0")" && pwd)"

export LD_LIBRARY_PATH="$m8_root/.local/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

if [ ! -x "$m8_root/_m8c/m8c" ]; then
  echo 'm8c is not built. Run SETUP/_setup_build_tools and SETUP/_build_m8c.'
  sleep 5
  exit 1
fi

echo "$governor" | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor >/dev/null

cleanup() {
  if [ "$audio_mode" = pulse ]; then
    sudo pkill -f pulse_wait || true
    sudo pkill -f pulseaudio_config.pa || true
  else
    pkill alsaloop || true
  fi
}
trap cleanup EXIT INT TERM

if [ "$audio_mode" = pulse ]; then
  "$m8_root/pulse_wait" &
else
  "$m8_root/alsaloop_wait" &
fi

cd "$m8_root/_m8c"
./m8c
