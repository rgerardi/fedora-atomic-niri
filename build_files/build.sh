#!/bin/bash

set -ouex pipefail

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1
dnf5 remove -y firefox.x86_64 firefox-langpacks.x86_64

dnf5 remove -y sddm sddm-* kde-settings* plasma-*

dnf5 autoremove -y

# this installs a package from fedora repos
#dnf5 install -y tmux

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

dnf5 -y group install virtualization --with-optional

dnf5 -y install SDL2_image \
		SDL3_image \
		SDL3_ttf \
		atuin \
		borgbackup \
		breeze-cursor-theme \
		breeze-gtk-common \
		breeze-gtk-gtk3 \
		breeze-gtk-gtk4 \
		breeze-icon-theme \
		brightnessctl \
		cascadia-fonts-all \
		chafa \
		curl \
		distrobox \
		dunst \
		fastfetch \
		fontawesome-fonts-all \
		foot \
		foot-terminfo \
		fprintd \
		fprintd-pam \
		fzf \
		gdisk \
		glow \
		google-noto-sans-fonts \
		google-noto-sans-mono-fonts \
		google-noto-serif-fonts \
		grim \
		gum \
		htop \
		imv \
		incus \
		incus-client \
		incus-tools \
		iwd \
		jetbrains-mono-fonts-all \
		lm_sensors \
		noctalia \
		parted \
		podman-compose \
		podman-machine \
		podman-tui \
		powertop \
		qt6ct \
		ramalama \
		rclone \
		socat \
		slurp \
		stow \
		swaybg \
		swayidle \
		tmux \
		vulkan-tools \
		waybar \
		wev \
		wl-clipboard \
		wofi \
		zsh \
		zsh-autosuggestions \
		zsh-syntax-highlighting \
		zoxide

dnf5 -y copr enable yalter/niri
dnf5 -y install niri
dnf5 -y copr disable yalter/niri

cat <<EOT > /etc/yum.repos.d/smallstep.repo
[smallstep]
name=Smallstep
baseurl=https://packages.smallstep.com/stable/fedora/
enabled=1
repo_gpgcheck=0
gpgcheck=1
gpgkey=https://packages.smallstep.com/keys/smallstep-0x889B19391F774443.gpg
EOT

dnf5 makecache && dnf5 install -y step-cli
dnf5 -y config-manager disable smallstep

curl https://pkgs.tailscale.com/stable/fedora/tailscale.repo -O --output-dir /etc/yum.repos.d/
dnf5 -y install tailscale
dnf5 -y config-manager disable tailscale-stable

dnf5 -y install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
dnf5 -y config-manager setopt fedora-cisco-openh264.enabled=1
dnf5 -y install rpmfusion-\*-appstream-data
dnf5 -y swap ffmpeg-free ffmpeg --allowerasing
dnf5 -y install mesa-va-drivers-freeworld libva-utils gstreamer1-plugin-openh264
dnf5 -y config-manager disable "rpmfusion*"
dnf5 -y install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
dnf5 -y install umbriel-nightly
dnf5 -y config-manager disable "terra-release*"

curl -fsSLo /etc/yum.repos.d/_copr:copr.fedorainfracloud.org:duxlabs:dms.repo https://copr.fedorainfracloud.org/coprs/duxlabs/dms/repo/fedora-$(rpm -E %fedora)/duxlabs-dms-fedora-$(rpm -E %fedora).repo
curl -fsSLo /etc/yum.repos.d/_copr:copr.fedorainfracloud.org:duxlabs:dux-repo.repo https://copr.fedorainfracloud.org/coprs/duxlabs/dux-repo/repo/fedora-$(rpm -E %fedora)/duxlabs-dux-repo-fedora-$(rpm -E %fedora).repo
dnf5 -y install kitty dms quickshell matugen

dnf5 list --installed kernel

dnf5 clean all

#### Example for enabling a System Unit File

#systemctl enable podman.socket

# kmscon holds the GPU (DRM master) and blocks niri from starting on tty1
systemctl mask kmsconvt@tty1.service
systemctl enable getty@tty1.service
