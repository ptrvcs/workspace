# Environment

Point-in-time snapshot captured on **2026-11-20**; updates may make it stale.

## Host configuration

| Item | Value |
| --- | --- |
| OS | Ubuntu 24.04.4 LTS (Noble Numbat) |
| Kernel | Linux 7.0.0-43-generic, x86_64 |
| CPU | AMD Ryzen 7 3700X (AVX2) |
| Session | GNOME on Wayland; X display `:0` also available |
| GPU | AMD Radeon RX 580 (Polaris 10, 8 GB), `amdgpu` driver |
| DRM devices | `/dev/dri/card1`, `/dev/dri/renderD128` |
| OpenGL | Mesa 26.2.6 (Kisak PPA), `radeonsi`, OpenGL 4.6 |
| Vulkan | RADV (`AMD Radeon RX 580 Series`), loader 1.3.275; llvmpipe CPU fallback also enumerated |
| 32-bit graphics | `mesa-vulkan-drivers` installed for `amd64` and `i386` |
| Displays | HDMI-2 2560×1440 (primary, `+0+0`); DVI-D-1 1920×1200 (`+2560+0`) |

Notes:

- No NVIDIA GPU is present. NVIDIA utility/firmware packages (525, 535, 580) are installed but inactive; do not remove them based on this inventory.
- `vulkaninfo` warns that the DZN ICD is skipped; this does not affect the RADV path.
- No Vulkan/Mesa override variables are set (`VK_ICD_FILENAMES`, `VK_DRIVER_FILES`, `VK_LAYER_PATH`, `MESA_VK_DEVICE_SELECT`, `DRI_PRIME`, `__NV_PRIME_RENDER_OFFLOAD`, `__GLX_VENDOR_LIBRARY_NAME`).
- Related: the Ableton Wine Staging prefix is documented in [architecture/home-studio-experiment.md](architecture/home-studio-experiment.md).

## Workspace devcontainer

No devcontainer is defined in this workspace yet (no `.devcontainer/` or `devcontainer.json` found).

When added, record here:

- Base image and how it is built
- GPU/DRI passthrough (`/dev/dri`) and Wayland/X11 socket mounts, if graphical tools are needed
- Mounted project paths (`/home/istvan/projects/*`); `/home/istvan/data` stays excluded per [AGENTS.md](AGENTS.md)
- Installed toolchains (for example Bazel for `home_color_system`)
