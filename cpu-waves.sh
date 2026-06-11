#!/usr/bin/env bash

get_mem_free_percent() {
  memory_pressure | awk '/System-wide memory free percentage:/ {print $5}' | tr -d '%'
}

UPDATE_INTERVAL=5
proc_pid=""
current_freq=""

echo "Playing ocean waves. CPU load modulates wave speed. Press Ctrl+C to stop."

cleanup() {
  echo -e "\nStopped."
  [[ -n "$proc_pid" ]] && kill "$proc_pid" 2>/dev/null && wait "$proc_pid" 2>/dev/null
  exit 0
}

trap cleanup INT

while true; do
  mem_free=$(get_mem_free_percent)
  freq=$(awk "BEGIN {printf \"%.3f\", 0.05 + 0.45 * ($mem_free / 100.0)}")

  if [[ -z "$current_freq" ]]; then
    changed=1
  else
    changed=$(awk "BEGIN {
      diff = $freq - $current_freq
      if (diff < 0) diff = -diff
      print (diff / $current_freq > 1) ? 1 : 0
    }")
  fi

  if [[ "$changed" == "1" ]]; then
    echo "Wave frequency: ${freq}Hz"
    play -n synth brownnoise synth pinknoise mix synth sine amod 0.1 "$freq" >/dev/null 2>&1 &
    new_pid=$!
    [[ -n "$proc_pid" ]] && kill "$proc_pid" 2>/dev/null && wait "$proc_pid" 2>/dev/null
    proc_pid=$new_pid
    current_freq=$freq
  fi

  sleep "$UPDATE_INTERVAL"
done