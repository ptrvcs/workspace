# Home Studio Experiment

## Objective

Run licensed Ableton Live 11 Suite with Max for Live on Ubuntu as a measured, low-latency experiment. The initial workflow covers the Focusrite Scarlett Solo, microphone or instrument recording, monitoring, external MIDI, and stock Max for Live devices.

Third-party Windows VST plugins, `snd-aloop`, custom PipeWire tuning, and permanent USB power-policy changes are not part of the initial setup.

## Measured Baseline

Collected on 2026-11-03. The active Scarlett profile was corrected from analog output plus S/PDIF input to Analog Stereo Duplex, then the analog input was saved as the default source.

| Item | Result |
| --- | --- |
| Operating system | Ubuntu 24.04.4 LTS |
| Kernel | `7.0.0-38-generic` |
| PipeWire | Active user service |
| WirePlumber | Active user service |
| PipeWire PulseAudio compatibility | Active user service |
| Focusrite Scarlett Solo | ALSA card `1`, capture and playback device `0` |
| Wine | Not installed |
| External MIDI controller | Not connected |
| Real-time scheduling limit | `0` |
| Locked-memory limit | `4100460` KiB |

PipeWire is fixed at 48 kHz. Its normal desktop quantum is 1024 frames. The Scarlett was initially selected for analog output but S/PDIF input, which cannot expose the microphone or instrument input. The device now uses `output:analog-stereo+input:analog-stereo`, and both the default source and sink are Scarlett analog stereo endpoints.

The Scarlett is recognized by the standard Linux USB-audio stack. This supports using PipeWire and WirePlumber as the system-wide audio foundation; no Focusrite vendor driver is required for the initial test.

## Short Buffer Probes

Each probe captured from the Scarlett at 48 kHz, stereo, 32-bit PCM while `pw-top` observed the live PipeWire graph. Temporary quantum overrides were cleared after the probes.

| Quantum | Per-cycle duration | Scarlett input/output errors | Result |
| --- | --- | --- | --- |
| 256 frames | 5.33 ms | 0 | Capture succeeded |
| 128 frames | 2.67 ms | 0 | Capture succeeded |
| 64 frames | 1.33 ms | 0 | Capture succeeded |

These are short five-second feasibility probes, not end-to-end latency measurements or stability certification. They establish that the native Scarlett path can run at 128 frames without observed PipeWire errors; a 10-minute simultaneous playback and recording test is still required before adopting 128 frames as the working profile.

## Wine Compatibility Baseline

| Component | Result |
| --- | --- |
| Wine | `9.0~repack-4build3` |
| Winetricks | `20240105-2` |
| PipeWire JACK compatibility | `1.0.5-1ubuntu3.3` |
| Ableton prefix | `~/.wine-ableton-live11` (64-bit) |
| Prefix Windows version | Windows 10.0.19043 |
| `pw-jack` validation | Wine command completed at 48 kHz / 128 frames |

The Ubuntu Wine 9.0 prefix exists and passed a minimal Wine command plus the same command wrapped in PipeWire JACK. It could not install Ableton, so it remains preserved as a failed installer experiment.

## Wine Staging Installation

| Component | Result |
| --- | --- |
| Runner | Wine Staging 11.19, managed under `~/.local/share/lutris/runners/wine/` |
| Ableton prefix | `~/.local/share/lutris/prefixes/ableton-live11` (64-bit) |
| Ableton version | Live 11 Suite 11.3.43 with Max for Live payload installed |
| Audio bridge | Launch Live with `pw-jack` and `PIPEWIRE_LATENCY=128/48000` |
| Browser callback | Linux `ableton://` handler forwards the authorization URL to Live in the Wine Staging prefix |

Wine Staging completed the installer despite non-vital Push 3 Windows-driver failures. Live starts and reaches its authorization dialog. The browser callback bridge is registered as `ableton-live11-url-handler.desktop`; it replaces the previous failed handoff to `gnome-software`.

## Verified Live Runtime

- The official authorization flow completed and Live reported `FoundBaseProduct: true`.
- Live's PipeWire input and output streams are routed to the Scarlett Solo analog capture and playback ports.
- The active Live playback node ran at 48 kHz with a 128-frame device quantum and no PipeWire errors in the sampled graph.
- Live also exposed a 44.1 kHz PulseAudio-facing input stream. Set the sample rate and audio driver explicitly in Live preferences before treating the 128-frame path as the production profile.

## WineASIO Installation

WineASIO 1.3.0 was built from upstream revision `b5e6681` as a 64-bit driver. Its Windows DLL and Linux JACK bridge were installed only in the Lutris-managed Wine Staging 11.19 runner, then registered only in the dedicated Ableton prefix. `HKLM\Software\ASIO\WineASIO` now contains the driver's expected CLSID.

The Ableton launch bridge exports a 48 kHz/128-frame PipeWire setting and WineASIO's two-input/two-output configuration. It leaves PipeWire responsible for starting JACK compatibility and asks WineASIO to connect to the physical Scarlett ports. Live must still be opened once to select `ASIO` and `WineASIO` in Preferences, set 48 kHz, and verify recording and monitoring.

On 2026-11-07, WineASIO's DLL, native JACK bridge, and target-prefix registration were verified with the Wine Staging runner. The Scarlett had regressed to the `output:analog-stereo+input:iec958-stereo` profile; restoring `output:analog-stereo+input:analog-stereo` made the analog capture node active again. The existing Live process remained a PipeWire-Pulse client, confirming that Live has not yet activated the WineASIO driver.

The WineASIO installation had deployed a 64-bit module whose internal name is `wineasio.dll` under the incompatible filename `wineasio64.dll`. This prevented Wine from loading its native bridge and produced Ableton's `Failed to open the audio device "WineASIO Driver"` error. The correctly named 64-bit Windows stub and Unix bridge are now installed in the Wine Staging runner, and the Ableton prefix's COM registration points to `wineasio.dll`. The replaced module files remain available under `~/.local/share/lutris/backups/wineasio-module-name-20261107-202449`.

Crash reports created after the repair confirm that Live opens WineASIO at 48 kHz with two input channels, two output channels, and a fixed 128-sample buffer. The reports contain no native exception or faulting module. Immediately before the prior crash, Live logged repeated Max for Live remote-script `Can't obtain live set at this time` failures and a missing `VIDDLL` Max package warning. These are correlated with loading the saved set, not yet a proven root cause. Test a fresh empty set before reopening the saved set; do not change the original set or audio configuration based on this evidence alone.

At the 1024-frame baseline, PipeWire confirmed a running JACK client for Live with `node.latency=1024/48000`, a 48 kHz clock, and no PipeWire node errors or xrun diagnostics. The host was not CPU-saturated. During the crackling report, however, GNOME Tracker's `tracker-extract-3` was continuously consuming one full CPU core while scanning Ableton Factory Pack files. This is a material confounder because Live's AudioCalc worker threads use normal scheduling. Test playback only after that extraction work is idle before changing the audio stack or assuming the CPU is insufficient.

Start Live from the executable desktop icon `Ableton Live 11 Suite` or run `~/.local/bin/ableton-live11`. Both launch paths use the same Wine Staging prefix and WineASIO settings.

For a Live crash, use the workspace skill `ableton-wine-crash-report-analysis`. It performs bounded, read-only analysis of the reports mapped from `C:\users\istvan\AppData\Roaming\Ableton\Live Reports` in this prefix.

## Implementation Sequence

1. Run a 10-minute native 48 kHz playback and capture stress test at 128 frames. Accept it only if there are no audible dropouts or Scarlett route loss; otherwise repeat at 256 frames.
2. Address the real-time scheduling limit only if the stress test shows it is a constraint. The current limit is `0`; do not change privileges merely because of the short probes.
3. Select `ASIO` and `WineASIO` in Live Preferences, set 48 kHz, and confirm the two Scarlett inputs and outputs appear.
4. Test Ableton's Wine Staging audio path at 48 kHz with the 1024-frame stability baseline, launched through PipeWire JACK using `pw-jack` and `PIPEWIRE_LATENCY=1024/48000`.
5. Validate audio recording, monitoring, overdub alignment, external MIDI, and a stock Max for Live device at the accepted audio setting.
6. Record the final launch command, rate, buffer, routing, known limitations, and recovery procedure here.

## Acceptance Evidence

- `arecord -l`, `aplay -l`, and PipeWire enumerate the Scarlett Solo.
- The selected 48 kHz profile completes a 10-minute playback and capture test without audible clicks, gaps, or device-route loss.
- Ableton runs in its dedicated Wine prefix, activates using the user-owned license, and sees Scarlett input and output at the accepted setting.
- Audio input, monitoring, external MIDI, and a stock Max for Live device work without crashes or route failures.

## Current Blockers

- The Ubuntu Wine 9.0 prefix remains a failed installer experiment. Do not retry it; use the Wine Staging prefix.
- An external MIDI controller is not currently connected.
- The 128-frame native stability test has not yet been run; only short feasibility probes are complete.
- WineASIO's module loading and COM registration are repaired. The Ableton launcher now requests 48 kHz with a 1024-frame WineASIO/PipeWire buffer; validate mixing/playback stability at this baseline before reducing latency again.
- The 1024-frame PipeWire/JACK graph is healthy; isolate active Tracker extraction before attributing remaining crackles to Live, Wine, or the Scarlett.
- The saved-set crash has no native faulting-module evidence. Max for Live remote-script errors and a missing `VIDDLL` package are the leading contributors; discriminate with a fresh empty set before further changes.



Buffer	Time available per cycle	Tradeoff
128	2.67 ms	Very responsive, demanding
256	5.33 ms	Good working baseline
512	10.67 ms	Much safer for large sessions
1024	21.33 ms	Good for mixing, poor for live software monitoring