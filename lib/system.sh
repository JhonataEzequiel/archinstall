#!/bin/bash
# system.sh — Prerequisites, mirrors, preset selection, DE, base features, AUR

# ---------------------------------------------------------------------------
# Prerequisites & mirrors
# ---------------------------------------------------------------------------

check_prerequisites() {
    if [[ ! -f /etc/arch-release ]]; then
        echo "Error: This script is designed for Arch Linux only."
        exit 1
    fi
    # multilib é necessário para Steam, Wine e os pacotes lib32-*
    sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
    sudo pacman -Sy --needed --noconfirm archlinux-keyring || exit 1
    sudo pacman -Su --noconfirm || exit 1
    install_pacman git
    for cmd in pacman sudo; do
        if ! command -v "$cmd" &>/dev/null; then
            echo "Error: $cmd is not installed."
            exit 1
        fi
    done
}

update_mirrors() {
    echo "Updating mirrorlist for faster downloads..."
    install_pacman "${mirrors_prereqs[@]}"

    # Detect country via IP for geographically closer mirrors.
    # Falls back to no --country flag (world-wide) if the lookup fails.
    local country country_arg=""
    country=$(curl -sf --max-time 5 "https://ipapi.co/country" 2>/dev/null || true)
    if [[ -n "$country" && "$country" =~ ^[A-Z]{2}$ ]]; then
        echo "Detected country: ${country} — filtering mirrors accordingly."
        country_arg="--country ${country}"
    else
        echo "Could not detect country. Using worldwide mirror list."
    fi

    sudo reflector $country_arg --sort rate --latest 20 --protocol https --save /etc/pacman.d/mirrorlist \
        || sudo reflector --sort rate --latest 20 --protocol https --save /etc/pacman.d/mirrorlist
    echo "Mirrorlist updated."
    sudo pacman -Syu --noconfirm
}

# ---------------------------------------------------------------------------
# Mode / preset selection
# ---------------------------------------------------------------------------

set_variables() {
    echo "Choose your installation method:"
    echo "1) Manual (choose everything yourself)"
    echo "2) GNOME + gaming"
    echo "3) GNOME, no gaming"
    echo "4) KDE Plasma + gaming"
    echo "5) KDE Plasma, no gaming"
    echo "6) Hyprland + gaming"
    echo "7) Hyprland, no gaming"
    echo "8) Exit"
    read -p "Enter 1-8: " mode

    if [[ ! "$mode" =~ ^[1-8]$ ]]; then
        echo "Invalid input."
        exit 1
    fi

    [[ "$mode" == "8" ]] && exit 0

    # Defaults for every preset (including manual mode — guards against set -u crashes)
    choiceTE=6        # terminal emulator: kitty (default for Hyprland)
    choiceTPKG=1      # terminal packages: yes
    choiceTTE=1       # terminal text editor: nano
    choiceAUR=1       # extra AUR packages: yes
    choiceSHELL=1     # shell: bash
    choiceSS=1        # starship / shell customization: yes
    choiceWI=2        # wine: no
    choicePRIN=2      # printer: no
    choiceLAUNCHER=1  # launcher: wofi
    choiceGM=2        # gaming: no

    case $mode in
        2) choiceDE=1; choiceGM=1; choiceTE=5 ;;
        3) choiceDE=1; choiceGM=2; choiceTE=5 ;;
        4) choiceDE=2; choiceGM=1; choiceTE=3 ;;
        5) choiceDE=2; choiceGM=2; choiceTE=3 ;;
        6) choiceDE=3; choiceGM=1; choiceTE=6 ;;
        7) choiceDE=3; choiceGM=2; choiceTE=6 ;;
    esac

    export mode choiceDE choiceTE choiceGM choiceTPKG choiceTTE \
           choiceAUR choiceSHELL choiceSS \
           choiceWI choicePRIN choiceLAUNCHER
}

# ---------------------------------------------------------------------------
# Desktop Environment
# ---------------------------------------------------------------------------

choose_de() {
    while true; do
        if [[ "$mode" == "1" ]]; then
            echo "Choose your Desktop Environment:"
            echo "1) GNOME"
            echo "2) KDE Plasma"
            echo "3) Hyprland  [default]"
            echo "4) Exit"
            read -p "Enter 1-4 [3]: " choiceDE
            choiceDE=${choiceDE:-3}
        fi

        case $choiceDE in
            1)
                echo "Installing GNOME..."
                install_pacman "${gnome_packages[@]}" && break || { echo "GNOME installation failed."; exit 1; }
                ;;
            2)
                echo "Installing KDE Plasma..."
                install_pacman "${kde_packages[@]}" && break || { echo "KDE installation failed."; exit 1; }
                ;;
            3)
                echo "Installing Hyprland base packages..."
                remove_pacman pipewire-jack 2>/dev/null || true
                install_pacman "${hyprland_packages[@]}" && {
                    break
                } || { echo "Hyprland installation failed."; exit 1; }
                ;;
            4)
                echo "Exiting."
                exit 0
                ;;
            *)
                echo "Invalid choice. Please enter 1, 2, 3, or 4."
                ;;
        esac
    done

    echo "Configuring display manager..."

    if systemctl is-enabled gdm &>/dev/null || \
       systemctl is-enabled plasmalogin &>/dev/null || \
       systemctl is-enabled ly@tty2.service &>/dev/null; then
        echo "A display manager is already enabled. Skipping."
    else
        case $choiceDE in
            1) sudo systemctl enable gdm                   && echo "Enabled GDM." ;;
            2) sudo systemctl enable plasmalogin           && echo "Enabled Plasma Login Manager." ;;
            3) sudo systemctl disable getty@tty2.service
               sudo systemctl enable ly@tty2.service       && echo "Enabled LY." ;;
        esac
    fi

    export choiceDE
}

# ---------------------------------------------------------------------------
# Base system features
# ---------------------------------------------------------------------------

# Timeshift (só em btrfs); grub-btrfs apenas se o bootloader for o GRUB
snapshot_setup() {
    [[ "$(findmnt -no FSTYPE /)" == "btrfs" ]] || return 0
    install_pacman timeshift
    if [[ -f /boot/grub/grub.cfg ]]; then
        install_pacman grub-btrfs inotify-tools
        sudo systemctl enable grub-btrfsd.service
    fi
}

bluetooth_setup() {
    if lsmod | grep -qi bluetooth; then
        sudo systemctl enable --now bluetooth.service
    fi
}

printer_support() {
    case $choicePRIN in
        1)
            install_pacman "${printer[@]}"
            sudo systemctl enable --now cups.socket
            sudo systemctl enable --now avahi-daemon.service
            sudo sed -i.bak '/^hosts:/c\hosts: files mymachines mdns_minimal [NOTFOUND=return] resolve [!UNAVAIL=return] dns myhostname' /etc/nsswitch.conf
            sudo usermod -aG lp,sys,wheel "$USER"
            ;;
    esac
}

install_basic_features() {
    install_pacman "${base_packages[@]}"
    _ibus_setup

    install_pacman "${audio[@]}"
    systemctl --user enable --now pipewire
    systemctl --user enable --now wireplumber

    install_pacman "${rendering_packages[@]}"

    sudo systemctl enable paccache.timer
    sudo systemctl enable --now ufw.service
    sudo ufw default deny incoming
    sudo ufw --force enable

    bluetooth_setup
    snapshot_setup
    [[ "$choiceDE" == "2" ]] && sudo systemctl enable power-profiles-daemon.service

    if [[ "$mode" == "1" ]]; then
        echo "Do you want to install printer support?"
        echo "1) Yes  2) No"
        read -p "Enter 1-2: " choicePRIN
    fi
    printer_support
}

# ---------------------------------------------------------------------------
# IBus — input method for accented characters in all applications
# (fixes first accented uppercase char being dropped in Firefox/Electron)
# ---------------------------------------------------------------------------

_ibus_setup() {
    local ENV_FILE="/etc/environment"
    local env_vars=(
        "GTK_IM_MODULE=ibus"
        "QT_IM_MODULE=ibus"
        "XMODIFIERS=@im=ibus"
    )
    for var in "${env_vars[@]}"; do
        grep -qF "$var" "$ENV_FILE" || echo "$var" | sudo tee -a "$ENV_FILE" > /dev/null
    done
    echo "IBus environment variables written to ${ENV_FILE}."
    case $choiceDE in
        1)
            # GNOME handles ibus natively — nothing extra needed beyond the env vars.
            echo "GNOME detected — ibus will be started automatically by the session."
            ;;
        2)
            # KDE Plasma: drop an autostart .desktop
            local autostart_dir="$HOME/.config/autostart"
            mkdir -p "$autostart_dir"
            cat > "$autostart_dir/ibus-daemon.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=IBus Daemon
Exec=ibus-daemon -drx
X-KDE-AutostartScript=true
EOF
            echo "IBus autostart entry created for KDE Plasma."
            ;;
        3)
            # Hyprland: o ibus é iniciado pelo conf/autostart.lua
            echo "IBus will be started by the Hyprland config."
            ;;
    esac
}

# ---------------------------------------------------------------------------
# AUR helper (yay) + Chaotic AUR
# ---------------------------------------------------------------------------

aur_setup() {
    if ! command -v yay &>/dev/null; then
        echo "Installing yay..."
        install_pacman "${base_packages[@]}"
        local tmp; tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/yay.git "$tmp/yay" &&
            (cd "$tmp/yay" && makepkg -si --noconfirm) ||
            { echo "ERRO: não foi possível instalar o yay."; exit 1; }
        rm -rf "$tmp"
    else
        echo "yay is already installed."
    fi

    if pacman -Qs chaotic-keyring &>/dev/null && \
       pacman -Qs chaotic-mirrorlist &>/dev/null && \
       grep -q '^\[chaotic-aur\]' /etc/pacman.conf; then
        echo "Chaotic AUR already configured."
    else
        echo "Setting up Chaotic AUR..."
        sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
        sudo pacman-key --lsign-key 3056513887B78AEB
        sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst'
        sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
        sudo tee -a /etc/pacman.conf > /dev/null << 'EOF'

[chaotic-aur]
Include = /etc/pacman.d/chaotic-mirrorlist
EOF
        sudo pacman -Syu --noconfirm
    fi

    if command -v timeshift &>/dev/null; then
        install_yay timeshift-autosnap
    fi
}
