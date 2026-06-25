# cpu-waves.sh

`cpu-waves.sh` is a Bash script that generates an ambient ocean wave sound effect whose wave speed dynamically changes based on the system's CPU and memory load. The sound frequency is modulated in real-time to reflect combined system load, providing an auditory indication of current resource usage.

---

## Description

This script continuously monitors system CPU usage and free memory percentage, calculates a combined load metric, and uses it to adjust the frequency of a synthesized wave sound. It utilizes the `play` command (from the SoX audio package) to generate and modulate sound waves, creating an evolving soundscape influenced by system performance.

- CPU usage is obtained via `top`.
- Memory free percentage is fetched via `memory_pressure` (macOS specific).
- Combined system load is the average of CPU usage and memory pressure (inverse of free memory).
- Synthesized waves adjust their frequency according to combined load, varying between 0.01 Hz and 0.5 Hz.
- The script runs indefinitely until interrupted (Ctrl+C).
- Proper cleanup ensures any background playback processes are terminated.

---

## Requirements

- macOS system (uses `memory_pressure` and `top -l 1`)
- [SoX (Sound eXchange)](http://sox.sourceforge.net/) installed for the `play` command
- Bash shell

---

## Usage

Make the script executable and run:

```bash
chmod +x cpu-waves.sh
./cpu-waves.sh
```

Press `Ctrl+C` to stop the script gracefully.

---

## Functions

### `get_mem_free_percent()`

Retrieves the percentage of free system memory.

- Runs: `memory_pressure`
- Parses output line matching `System-wide memory free percentage:` and extracts the numeric percentage value.
- Returns the free memory percentage as an integer without the `%` symbol.

### `get_cpu_usage_percent()`

Retrieves the current system CPU usage percentage.

- Runs: `top -l 1 -s 0` (single-snapshot mode)
- Extracts `CPU usage` line, obtains user and system CPU percentages.
- Returns the sum of user and system CPU usage as a float number.

---

## Script Variables

| Variable         | Description                                                    |
|------------------|----------------------------------------------------------------|
| `UPDATE_INTERVAL`| Interval in seconds between system load checks (default 5s).  |
| `proc_pid`       | PID of the currently running `play` process for sound output. |
| `current_freq`   | Last frequency used for wave modulation to detect changes.    |

---

## Main Loop Behavior

Every `UPDATE_INTERVAL` seconds:

1. Collect current memory free percentage using `get_mem_free_percent`.
2. Collect current CPU usage percentage using `get_cpu_usage_percent`.
3. Calculate memory pressure percentage as `100 - mem_free`.
4. Calculate combined system load as the average of CPU usage and memory pressure, clamped between 1% and 100%.
5. Map combined load to a frequency `freq` between 0.01 and 0.5 Hz.
6. If the frequency differs by more than 10% from the previous frequency:
   - Output the current wave frequency and combined load.
   - Start a new `play` process generating brown noise, pink noise, and sine wave modulated at frequency `freq`.
   - Gracefully fade out the previous sound after 2 seconds.
7. Sleep for the defined interval and repeat.

---

## Signal Handling

- On `SIGINT` (`Ctrl+C`), the `cleanup` function is invoked:
  - Prints "Stopped."
  - Kills any ongoing `play` process to stop sound immediately.
  - Exits script.

---

## Return Values

This script runs indefinitely until manually stopped. It does not return a value but uses the exit status:

- `0` on normal termination by user interrupt.
- Non-zero if an unexpected error occurs.

---

## Example Output

```text
Playing ocean waves. CPU load modulates wave speed. Press Ctrl+C to stop.
Wave frequency: 0.113Hz (Combined load: 14%)
Wave frequency: 0.185Hz (Combined load: 36%)
Wave frequency: 0.326Hz (Combined load: 65%)
...
```

---

## Notes

- The script is macOS-specific due to dependence on `memory_pressure` and BSD `top`.
- The `play` command must be installed; otherwise, sound generation will fail.
- The script adjusts frequency gradually to avoid abrupt sound changes.
- Background processes are managed carefully to prevent overlapping sounds or resource leaks.

---

## Troubleshooting

### No sound output

- Ensure SoX is installed and the `play` command is available.
- Check system sound settings and volume.

### Script errors regarding `memory_pressure`

- This utility exists only on macOS; the script will not work on other platforms.

### High CPU usage by script itself

- The script is designed to be lightweight with a 5-second sleep interval.
- Reducing `UPDATE_INTERVAL` can cause higher CPU use.

---

## License

This script is released under MIT License (or specify as appropriate). Use and modify freely.
