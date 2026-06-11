#!/usr/bin/env bash

get_mem_free_percent() {
  memory_pressure | awk '/System-wide memory free percentage:/ {print $5}' | tr -d '%'
}

get_cpu_usage_percent() {
  top -l 1 -s 0 | grep "CPU usage" | awk '{user=$3; sys=$5; gsub(/%/, "", user); gsub(/%/, "", sys); print user + sys}'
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
  cpu_usage=$(get_cpu_usage_percent)

  # Calculate memory pressure percentage (inverse of free memory percent)
  mem_pressure=$(awk "BEGIN {print 100 - $mem_free}")

  # Calculate combined load percentage (average of CPU and memory pressure)
  combined_load=$(awk "BEGIN {load=($cpu_usage + $mem_pressure) / 2; if(load < 1) load=1; if(load > 100) load=100; print load}")

  # Calculate frequency based on combined load, normalized to range 0.01 to 0.5
  freq=$(awk "BEGIN {printf \"%.3f\", 0.01 + 0.49 * ($combined_load / 100)}")

  if [[ -z "$current_freq" ]]; then
    changed=1
  else
    changed=$(awk "BEGIN {
      diff = $freq - $current_freq
      if (diff < 0) diff = -diff
      print (diff / $current_freq > 0.1) ? 1 : 0
    }")
  fi

  if [[ "$changed" == "1" ]]; then
    echo "Wave frequency: ${freq}Hz (Combined load: ${combined_load}%)"
    play -n synth brownnoise synth pinknoise mix synth sine amod 0.1 "$freq" >/dev/null 2>&1 &
    new_pid=$!
    # Fade out old process after 2 seconds, do not kill immediately to avoid sound interruption
    if [[ -n "$proc_pid" ]]; then
      old_pid=$proc_pid
      ( sleep 2; kill "$old_pid" 2>/dev/null ) &
    fi
    proc_pid=$new_pid
    current_freq=$freq
  fi

  sleep "$UPDATE_INTERVAL"
done