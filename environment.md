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
- Related: the Ableton Wine Staging prefix is documented in [architecture/home-studio.md](architecture/home-studio.md).

## Workspace devcontainer

Defined in `.devcontainer/` (Ubuntu 24.04, runs as in-container `root` under rootless Docker, `--cap-drop=ALL`, `no-new-privileges`, 8 GB memory cap). Only the workspace and the two project repos are bind-mounted, at `/workspace` and `/workspace/projects/{home_color_system,music_player}` (host: `/home/istvan/workspace`, `/home/istvan/projects/*`); no Docker socket, no `/dev/dri`, no display sockets, no `/home/istvan/data`. A named volume `istvan-devcontainer-cache` is mounted at `/root/.cache` (Bazel/pip caches persist across rebuilds). Toolchains: build-essential, clang, Bazelisk v1.25.0 (as `bazel`), Python 3, Node.js. Qt for `home_color_system` is not installed yet. VS Code extensions installed in the container: ms-python.python, ms-vscode.cpptools, BazelBuild.vscode-bazel.

### Security aspects

- **Rootless Docker is required.** The daemon runs as user `istvan` (socket `/run/user/1000/docker.sock`, `docker context use rootless`). Do not add the user to the `docker` group: that is root-equivalent on the host and any process run as the user could bypass the container.
- **Container root is not host root.** User namespaces map in-container uid 0 to host uid 1000, so an escape yields only the privileges of `istvan`.
- **Hardening flags:** `--cap-drop=ALL`, `no-new-privileges`, `--pids-limit=2048`, `--memory=8g` (limits need cgroup v2 delegation to the user session).
- **Exposure is limited to mounted paths.** The workspace and the two project repos are writable from the container; everything else in the home directory, `/home/istvan/data`, SSH keys and the Docker socket are not mounted.
- **No GPU, display or device access.** Add `/dev/dri` or X11/Wayland sockets only when a graphical tool needs them, and record it here.
- **Residual risk:** the container has network access and can modify or delete mounted files; rely on git for recovery and push only after review.
- **Setup:** `sudo apt install -y docker-ce-rootless-extras uidmap dbus-user-session`, then `dockerd-rootless-setuptool.sh install`, `systemctl --user enable --now docker`, `docker context use rootless`.
