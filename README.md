# bloxOS

A custom immutable **KDE Plasma** Linux OS built with **BlueBuild** (Universal Blue / Fedora Atomic), tailored for running **Roblox**, **Roblox Studio**, and Roblox creator tooling on **workstations and VMs**.

## Image Variants

| Image | Base | Target Hardware |
| :--- | :--- | :--- |
| `bloxos` | `ghcr.io/ublue-os/aurora:stable` | VMs (QEMU/KVM, VMware, VirtualBox), AMD & Intel workstations |
| `bloxos-nvidia` | `ghcr.io/ublue-os/aurora-nvidia-open:stable` | NVIDIA workstations (RTX 20-series / GTX 16-series and newer) |
| `bloxos-web` | `qemux/qemu:latest` + pre-installed `bloxos` disk | Browser-based VM (`http://localhost:8006`) via Docker |

> **Older NVIDIA GPUs (GTX 10-series / Maxwell / Pascal):** Change `base-image` in `recipes/bloxos-nvidia.yml` from `aurora-nvidia-open` to `ghcr.io/ublue-os/aurora-nvidia`.

## What's Included

- **Roblox Player:** [Sober](https://sober.vinegarhq.org/) (`org.vinegarhq.Sober` via Flathub)
- **Roblox Studio:** [Vinegar](https://vinegarhq.org/) (`org.vinegarhq.Vinegar` via Flathub, pre-configured with `DXVK` + `gamemode`)
- **Creator & Dev Tools:**
  - **Visual Studio Code** (`code` RPM from Microsoft's repo, avoiding Flatpak sandbox friction)
  - **Blender** (`org.blender.Blender` via Flathub)
  - **Git**, **curl**, **gamemode**, **mangohud**
  - **Rokit + Rojo** (`bloxos-setup` installs Rokit, adds `rojo-rbx/rojo` globally, and installs the `evaera.vscode-rojo` and `johnnymorganz.luau-lsp` VS Code extensions on first login)
- **VM Integration:** `qemu-guest-agent` (enabled by default) and `spice-vdagent`

## Repository Layout

- `.github/workflows/build.yml` — GitHub Actions matrix build for `bloxos` and `bloxos-nvidia`
- `recipes/bloxos.yml` & `recipes/bloxos-nvidia.yml` — Top-level BlueBuild recipes
- `recipes/common.yml` — Shared packages, Flatpaks, systemd units, and file overlays
- `files/dnf/vscode.repo` — Official Microsoft VS Code DNF repo
- `files/system/` — Files copied directly into `/` of the OS image (`bloxos-setup`, Vinegar defaults, `/etc/profile.d/rokit.sh`, `.desktop` entries)

## Quick Start

### 1. Push to GitHub to Build Images
1. Create a GitHub repository and push this folder to `main`.
2. In GitHub **Settings → Actions → General**, ensure **Workflow permissions** allow **Read and write permissions** so GitHub Actions can push to GHCR (`ghcr.io/goober-asteriphos/bloxos` and `ghcr.io/goober-asteriphos/bloxos-nvidia`).
3. *(Optional, recommended for production)* Enable Cosign signing:
   - Run `cosign generate-key-pair` locally, commit `cosign.pub` to the repo root, add `cosign.key` as the `SIGNING_SECRET` repository secret, and uncomment the `signing` module in `recipes/common.yml` and `cosign_private_key` in `.github/workflows/build.yml`.

### 2. Generate a Bootable Installer ISO
On a Linux machine with Podman + `bluebuild` installed:

```bash
# Standard (VMs / AMD / Intel)
sudo bluebuild generate-iso --iso-name bloxos.iso image ghcr.io/goober-asteriphos/bloxos:latest

# NVIDIA workstations
sudo bluebuild generate-iso --iso-name bloxos-nvidia.iso image ghcr.io/goober-asteriphos/bloxos-nvidia:latest
```

### 3. Rebase an Existing Fedora Atomic / Aurora / Kinoite System
```bash
sudo bootc switch ghcr.io/goober-asteriphos/bloxos:latest
# or for NVIDIA:
sudo bootc switch ghcr.io/goober-asteriphos/bloxos-nvidia:latest
```

### 4. Run in a Web Browser via Docker (`dockurr/windows` style)
You can run **bloxOS** inside Docker using [docker-compose.yml](docker-compose.yml) (powered by `qemux/qemu`) and open the desktop in your browser:

```bash
docker compose up -d
```

Then open **http://localhost:8006** and log in with:
* **Username:** `bloxos`
* **Password:** `bloxos`

> **Docker VM Notes:**
> * On **Linux**, `/dev/kvm` works natively. Uncomment `GPU: "Y"` and `/dev/dri` in `docker-compose.yml` for 3D VirGL acceleration.
> * On **Windows Docker Desktop**, nested KVM requires Windows 11 with `nestedVirtualization=true` in `%USERPROFILE%\.wslconfig`. Without `/dev/kvm`, remove the `/dev/kvm` device line and uncomment `KVM: "N"` (software emulation—usable for OS testing, VS Code, and Rojo, but too slow for 3D gameplay).

## VM Notes (QEMU/KVM, VirtualBox, VMware)

- Both **Sober** and **Roblox Studio (Vinegar)** require hardware 3D acceleration (OpenGL/Vulkan).
- On **QEMU/KVM (`virt-manager` / Proxmox)**, enable **VirtIO GPU with 3D Acceleration** (VirGL / Vulkan Venus) or use **VFIO GPU passthrough**.
- If Roblox Studio fails to open under `DXVK` inside a VM without full Vulkan support, change `renderer = "DXVK"` to `renderer = "OpenGL"` in:
  `~/.var/app/org.vinegarhq.Vinegar/config/vinegar/config.toml`

## First Login Notes

- On first KDE login, `bloxos-firstboot.desktop` launches `bloxos-setup` in a terminal to install **Rokit**, **Rojo**, **VS Code extensions**, and configure `roblox-player://` and `roblox-studio://` URI handlers. You can re-run it anytime from the KDE menu (**bloxOS Setup**) or by running `bloxos-setup`.
- Launch **Sober** once after setup to complete its guided Roblox Android package setup.
