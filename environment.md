# Graphics Environment

System graphics inventory captured on **2026-11-20 21:34 +01:00**. This is a point-in-time snapshot of read-only system probes; package or driver updates may make it stale.

## Operating system and display session

| Item | Observed value |
| --- | --- |
| OS | Ubuntu 24.04.4 LTS (Noble Numbat) |
| Kernel | Linux 7.0.0-43-generic, x86_64 |
| Desktop/session | GNOME on Wayland (`XDG_SESSION_TYPE=wayland`) |
| Display interfaces | `WAYLAND_DISPLAY=wayland-0`; X display `:0` is also available |
| DRM devices | `/dev/dri/card1` and `/dev/dri/renderD128` |

## Graphics hardware and active driver

- **GPU:** AMD Radeon RX 580 Series, Ellesmere/Polaris 10, PCI ID `1002:67df`, 8 GB dedicated VRAM reported by Mesa. PCI subsystem vendor is MSI.
- **Kernel driver:** `amdgpu`; it is loaded and is the only AMD/NVIDIA GPU kernel module observed in the module list.
- **Active OpenGL renderer:** AMD Radeon RX 580 Series (`radeonsi`, Polaris 10, ACO; DRM 3.64).
- **OpenGL:** Direct rendering enabled; Mesa 26.2.6 from the Kisak Mesa PPA; OpenGL 4.6 core/compatibility and OpenGL ES 3.2 reported.
- No NVIDIA GPU was listed by PCI probing. `nvidia-smi` is installed but failed to communicate with an NVIDIA driver. Several NVIDIA utility/common/firmware packages are installed (versions 525, 535, and 580); this alone does not mean an NVIDIA GPU is active.

## Vulkan

- Vulkan loader/tool version: 1.3.275.
- **Working discrete-device driver:** RADV, reporting `AMD Radeon RX 580 Series (RADV POLARIS10)`, Mesa 26.2.6 (Kisak PPA), Vulkan device API 1.4.354.
- **Software fallback also enumerated:** llvmpipe (LLVM 21.1.8), CPU device.
- `mesa-vulkan-drivers` is installed for both `amd64` and `i386`, which is relevant to 64-bit and 32-bit Steam/Proton graphics paths.
- `vulkaninfo --summary` emitted a loader warning: the DZN ICD (`libvulkan_dzn.so`) returned `-9` during instance creation and was skipped. The command still completed and enumerated the RX 580 through RADV. This warning is not, by itself, evidence that the AMD Vulkan path is broken.
- Other Vulkan ICD manifests are present in `/usr/share/vulkan/icd.d/` for Asahi, DZN, Freedreno, gfxstream, Intel, llvmpipe, Nouveau, RADV, and Virtio. Their presence does not indicate that corresponding hardware is installed or active.

## Connected displays

`xrandr --current` reported a combined desktop size of **4480 × 1440** at about 59.9 Hz, both displays positioned side-by-side:

| Connector | Status | Current mode | Position |
| --- | --- | --- | --- |
| HDMI-2 | Connected, primary | 2560 × 1440 @ 59.91 Hz | `+0+0` |
| DVI-D-1 | Connected | 1920 × 1200 @ 59.88 Hz | `+2560+0` |

DRM connector status agrees that the DVI-D and HDMI-A-2 outputs are connected; the other listed GPU outputs are disconnected.

## Relevant installed graphics packages

- Mesa OpenGL and Vulkan driver packages are installed, including 32-bit Mesa GL/Vulkan packages.
- `libvulkan1` and `vulkan-tools` are installed; `mesa-utils` is installed.
- The active Mesa version reported by OpenGL/Vulkan is 26.2.6 (Kisak PPA).
- NVIDIA utility and firmware packages are also present, but no NVIDIA GPU/driver was observed as active in this snapshot. Do not remove packages based only on this inventory.

## Graphics environment overrides

No values were set for the checked overrides: `VK_ICD_FILENAMES`, `VK_DRIVER_FILES`, `VK_LAYER_PATH`, `MESA_VK_DEVICE_SELECT`, `DRI_PRIME`, `__NV_PRIME_RENDER_OFFLOAD`, and `__GLX_VENDOR_LIBRARY_NAME`.

## Relevance to Steam / The Elder Scrolls Online

The host has an active AMD GPU and a working RADV Vulkan device, so the basic host Vulkan stack is present. The host-only snapshot did not establish which GPU ESO uses; the live process inspection below confirms that ESO can access the AMD render node and maps RADV. This still does not diagnose the blank-screen symptom. Proton Experimental was confirmed from the running process; the Steam client version, launch options, per-game compatibility settings, and ESO/Proton logs were not inspected. The Ableton Wine Staging prefix documented in `architecture/home-studio-experiment.md` is separate and was not changed or tested here.

### Live ESO process snapshot — 2026-11-20

- Steam AppID `306130` is running `eso64.exe` through **Proton Experimental**, launched from the Steam Snap client and Steam Linux Runtime 4.
- The active ESO process has `WINEPREFIX` and `STEAM_COMPAT_DATA_PATH` set to the AppID 306130 prefix under `~/data/Games/steamapps/compatdata/306130/`.
- The ESO process has open file descriptors to `/dev/dri/renderD128`, which maps to the AMD GPU identified above.
- Its mapped graphics libraries include Steam's `libvulkan_radeon.so` (RADV) and `libvulkan_lvp.so` (llvmpipe). RADV plus the AMD render-node handle indicate that the hardware Vulkan path is available to the game; the presence of the llvmpipe library alone does not mean the game selected software rendering.
- DZN and Asahi Vulkan libraries were also mapped, consistent with the loader discovering multiple ICDs. Their mapping does not show that ESO selected them.
- The process maps `d3d11.dll`, `dxgi.dll`, and `d3d12core.dll` from its Proton prefix. These filenames alone do not identify which API path ESO is actively presenting with.
- At the process snapshot, ESO had been running for about 43 seconds and showed approximately 395% CPU usage. This is a momentary sample, not proof of a hang or normal rendering.
- The Steam launch command indicates that the Steam overlay is injected. No full process environment or game log was collected; only an allowlist of compatibility-path variables was queried.

This process evidence confirms that ESO starts under the requested Proton version and reaches the AMD Vulkan device. It does **not** prove that the game's window is displaying correctly or identify why the screen may remain blank. ESO/Proton logs and most game settings remain unexamined; the follow-up below records the display settings that were checked.

### Follow-up after Steam Overlay was disabled — 2026-11-20

- A new `eso64.exe` process was observed (PID 16491, started at 21:39:15), confirming the game had been restarted after the earlier process snapshot.
- The new process still had three open handles to `/dev/dri/renderD128` and mapped RADV (`libvulkan_radeon.so`). Its snapshot was about one minute after start and showed approximately 316% CPU; this is not enough to determine whether rendering is stuck.
- ESO's existing `UserSettings.txt` reported `SET FULLSCREEN "1"`, `SET FullscreenWidth "2560"`, and `SET FullscreenHeight "1440"`. This matches the primary monitor's mode, but exclusive fullscreen remains a useful variable to rule out under Wayland.
- `gameoverlayrenderer.so` was still mapped after the setting change. Steam may preload the overlay hook even when the in-game overlay is disabled, so this alone does not prove the overlay is active or that the setting failed.

After confirming ESO was closed, changed only `SET FULLSCREEN` from `"1"` to `"0"` in its user settings. The existing windowed resolution remains 1024 × 768. This did not resolve the blank screen. A later closed-game settings check found `SET HDR_ENABLED "1"` while `SET HDR_MODE "0"`; no HDR metadata was exposed by the checked DRM sysfs nodes. As a separate diagnostic, changed `SET HDR_ENABLED` to `"0"` while leaving `HDR_MODE` and all other settings untouched. This is a test, not a confirmed root cause. To roll back, restore `HDR_ENABLED` to `"1"`; to restore the earlier display mode, set `FULLSCREEN` back to `"1"`.

### Latest blank-window check — 2026-11-20

- The latest launch used **Proton 11.0** (`proton_11`), not Proton Experimental. ESO remained active and its settings still showed `FULLSCREEN "0"` and `HDR_ENABLED "0"`.
- XWayland created an `Elder Scrolls Online` window at approximately 1032 × 802, plus launcher windows. The ESO process was using CPU and held three descriptors to `/dev/dri/renderD128`; its mappings included Steam's RADV Vulkan library. Thus the game process and window exist, but this does not prove a rendered frame was presented.
- The recent Steam compatibility log showed no explicit ESO graphics failure. It contains Steam overlay preload warnings that a 32-bit overlay library was offered to a 64-bit process (and vice versa) and ignored. Those warnings alone are not evidence of the blank-screen cause.
- No Proton game log was present in the checked paths. Next diagnostic: enable Proton logging for one launch with `PROTON_LOG=1 %command%` in ESO's Steam launch options. Under the Steam Snap, the log is at `~/snap/steam/common/steam-306130.log` rather than the ordinary home directory.

### Proton log result — 2026-11-20

- Confirmed `PROTON_LOG=1` reached the Proton process; the log header identifies Proton 11.0 and AppID 306130.
- After ESO and Proton exited, the saved log size was approximately 3.29 GB. Most of it is high-volume Wine SEH tracing.
- The first `EXCEPTION_ILLEGAL_INSTRUCTION` (`0xc000001d`) sequence appears shortly after `eso64.exe` loads, with repeated exception addresses in the game's image and the vectored handler returning `0xffffffff` (unhandled). The captured startup excerpt shows no D3D11/Vulkan device initialization before this first exception sequence. This points to an early game/runtime startup failure, before a clear renderer initialization, but does not identify the root cause.
- The host CPU is an AMD Ryzen 7 3700X and reports AVX2 support, so a simple lack of AVX2 is not supported by the evidence.
- **Remove `PROTON_LOG=1` from the Steam launch options before another launch.** Do not leave this high-volume trace enabled; it can consume substantial disk space quickly. Preserve the log for now; do not print or share it in full.
- Next practical check: with logging disabled, use Steam's **Verify integrity of game files** for ESO, then launch once with the current Proton 11.0 selection and note whether the launcher itself appears and whether the ESO window remains blank.

### Subsequent retry — 2026-11-20

- The latest observed ESO process is running under Proton Experimental again, with `FULLSCREEN "0"` and `HDR_ENABLED "0"` still saved.
- `PROTON_LOG` is not present in the current Proton process environment; the 3.29 GB log has not changed since the previous run stopped.
- The Steam content log does not provide an explicit AppID 306130 integrity-validation result in the inspected entries, so whether file verification was completed is unknown.

## Collection notes

The host inventory was collected with read-only probes: `/etc/os-release`, `uname`, `lspci -nnk`, `/dev/dri`, `glxinfo -B`, `vulkaninfo --summary`, `xrandr --current`, DRM connector status, `modinfo`/`lsmod`, selected Vulkan environment variables, and a filtered `dpkg-query` package list. No drivers or packages were changed. The later fullscreen preference change is documented above.