# Home Studio

Current configuration for running licensed Ableton Live 11 Suite (with Max for Live) on Ubuntu, using a Focusrite Scarlett Solo.

## Audio stack

| Item | Value |
| --- | --- |
| OS | Ubuntu 24.04.4 LTS |
| Audio server | PipeWire + WirePlumber + PipeWire-Pulse (user services) |
| Interface | Focusrite Scarlett Solo, ALSA card `1`, standard USB-audio (no vendor driver) |
| Scarlett profile | `output:analog-stereo+input:analog-stereo` (S/PDIF input cannot expose the mic/instrument input; the profile has regressed before, so re-check it if input disappears) |
| Sample rate | 48 kHz |
| Working buffer | 1024 frames (21.33 ms); lower buffers are not yet validated |
| Real-time scheduling limit | `0` (unchanged) |

## Wine

| Item | Value |
| --- | --- |
| Runner | Wine Staging 11.19 under `~/.local/share/lutris/runners/wine/` |
| Prefix | `~/.local/share/lutris/prefixes/ableton-live11` (64-bit) |
| Ableton | Live 11 Suite 11.3.43 with Max for Live, licensed and authorized |
| Browser callback | `ableton-live11-url-handler.desktop` forwards `ableton://` URLs to Live |
| ASIO driver | WineASIO 1.3.0 (upstream `b5e6681`, 64-bit), installed in the runner and registered only in the Ableton prefix |

WineASIO must be installed as `wineasio.dll` (not `wineasio64.dll`) with its Unix bridge in the runner; the prefix's COM registration points to `wineasio.dll`.

## Launch

Start Live from the `Ableton Live 11 Suite` desktop icon or `~/.local/bin/ableton-live11`. Both use the Wine Staging prefix, `pw-jack`, 48 kHz / 1024-frame PipeWire latency, and WineASIO with two inputs and two outputs connected to the Scarlett ports.

In Live Preferences, use driver type `ASIO`, device `WineASIO`, and 48 kHz.

## Known issues

- The Ubuntu Wine 9.0 prefix `~/.wine-ableton-live11` is a failed installer experiment; do not use it.
- No external MIDI controller is connected.
- The 10-minute playback/capture stress test at 128 frames has not been run. Short probes at 64, 128, and 256 frames captured without errors.
- Crackling was observed while GNOME `tracker-extract-3` was scanning Ableton Factory Pack files; let it go idle before attributing artifacts to Live, Wine, or the Scarlett.
- A saved-set crash showed no faulting module. Max for Live remote-script errors and a missing `VIDDLL` package are the leading suspects; test a fresh empty set first.
- For Live crash analysis, use the `ableton-wine-crash-report-analysis` skill (reports at `C:\users\istvan\AppData\Roaming\Ableton\Live Reports` in the prefix).

## Buffer reference

| Buffer | Time per cycle | Tradeoff |
| --- | --- | --- |
| 128 | 2.67 ms | Very responsive, demanding |
| 256 | 5.33 ms | Good working baseline |
| 512 | 10.67 ms | Much safer for large sessions |
| 1024 | 21.33 ms | Good for mixing, poor for live software monitoring |
