#!/usr/bin/env bash
set -euo pipefail

# -----------------------------------------------------------------------------
# 1. Pre-flight Checks & Setup
# -----------------------------------------------------------------------------
if [[ $EUID -ne 0 ]]; then
   echo "CRITICAL ERROR: This script must be run as root (or via sudo)." >&2
   exit 1
fi

echo "==> Cleaning DNF cache..."
dnf clean packages

echo "==> Enabling RPM Fusion Repositories..."
FEDORA_VERSION=$(rpm -E %fedora)
dnf install -y \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm" || true

echo "==> Enabling COPR Repositories..."
dnf copr enable -y alternateved/keyd

echo "==> Setting up Official Charmbracelet Repository..."
cat <<'EOF' > /etc/yum.repos.d/charm.repo
[charm]
name=Charm
baseurl=https://repo.charm.sh/yum/
enabled=1
gpgcheck=1
gpgkey=https://repo.charm.sh/yum/gpg.key
EOF

echo "==> Upgrading Base System..."
dnf upgrade -y

# -----------------------------------------------------------------------------
# 2. Package Lists Definition
# -----------------------------------------------------------------------------
RPM_PACKAGES=(
  fish
  git
  curl
  wget
  7zip
  unrar
  keyd
  neovim
  helix
  kitty
  golang
  dotnet-sdk-10.0
  rustup
  python3
  python3-pip
  podman
  podman-compose
  podman-docker
  ripgrep
  fd-find
  fzf
  zoxide
  eza
  btop
  fastfetch
  crush
  keepassxc
  qbittorrent
  krita
  steam
  spectacle
  gwenview
  flatpak-kcm
)

# -----------------------------------------------------------------------------
# 3. Assert All RPM Packages Simultaneously
# -----------------------------------------------------------------------------
echo "==> Asserting RPM package availability..."

MISSING_PKGS=()

for pkg in "${RPM_PACKAGES[@]}"; do
  if ! dnf repoquery --quiet "$pkg" &>/dev/null && ! dnf repoquery --quiet --installed "$pkg" &>/dev/null; then
    MISSING_PKGS+=("$pkg")
  fi
done

if [[ ${#MISSING_PKGS[@]} -gt 0 ]]; then
  echo "CRITICAL ERROR: The following packages could not be resolved by DNF:" >&2
  printf ' - %s\n' "${MISSING_PKGS[@]}" >&2
  echo "Aborting execution to prevent partial system configuration." >&2
  exit 2
fi

# -----------------------------------------------------------------------------
# 4. Installation Execution
# -----------------------------------------------------------------------------
echo "==> Installing Development Tools Group..."
dnf group install -y "Development Tools" || dnf install -y @development-tools

echo "==> Installing Core RPM Packages..."
dnf install -y "${RPM_PACKAGES[@]}"

echo "==> Enabling System Podman Socket..."
systemctl enable --now podman.socket

echo "==> Setting up Flatpak & Flathub..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

FLATPAK_APPS=(
  app.zen_browser.zen
  net.cozic.joplin_desktop
  com.visualstudio.code
  dev.zed.Zed
)

echo "==> Installing Flatpak Applications..."
if [[ ${#FLATPAK_APPS[@]} -gt 0 ]]; then
  flatpak install -y flathub "${FLATPAK_APPS[@]}"
fi

# -----------------------------------------------------------------------------
# 5. Post-flight Verification
# -----------------------------------------------------------------------------
echo "==> Asserting binary installations..."
CRITICAL_BINARIES=(hx nvim fish go dotnet podman keyd crush)

FAILED_BINARIES=()
for bin in "${CRITICAL_BINARIES[@]}"; do
  if ! command -v "$bin" &>/dev/null; then
    FAILED_BINARIES+=("$bin")
  fi
done

if [[ ${#FAILED_BINARIES[@]} -gt 0 ]]; then
  echo "CRITICAL VERIFICATION FAILURE: The following binaries were not found in PATH:" >&2
  printf ' - %s\n' "${FAILED_BINARIES[@]}" >&2
  exit 3
fi

echo "==> System Installation Complete and Asserted Successfully! Run ./setup.sh (WITHOUT sudo)."
