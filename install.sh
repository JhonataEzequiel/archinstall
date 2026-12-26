#!/bin/bash
set -uo pipefail

cd "$(dirname "$(readlink -f "$0")")" || exit 1

if (( EUID == 0 )); then
    echo "Rode como usuário normal (com sudo), não como root."; exit 1
fi

source lib/packages.sh
source lib/system.sh
source lib/terminal.sh
source lib/shell.sh
source lib/drivers.sh
source lib/software.sh
source lib/noctalia.sh

# ---------------------------------------------------------------------------
# Sudo — ask for the password once and keep the cache alive for the entire
# script via a background loop (sudo -v every 60 s).
# The ticket is invalidated and the background process is killed on exit.
# ---------------------------------------------------------------------------
echo "This script requires administrator privileges."
sudo -v || { echo "ERROR: sudo authentication failed."; exit 1; }

( while true; do sudo -v; sleep 60; done ) &
_SUDO_KEEPALIVE_PID=$!

_cleanup() {
    kill "$_SUDO_KEEPALIVE_PID" 2>/dev/null
    sudo -k
}

trap '_cleanup' EXIT

check_prerequisites
update_mirrors
set_variables
choose_de
install_basic_features
aur_setup
terminal_text_editors_setup
terminal_setup
shell_setup
wine_setup
install_video_drivers
gaming_setup
extra_setup
noctalia_setup

echo ""
if (( ${#FAILED[@]} )); then
    echo "ATENÇÃO: estes pacotes falharam: ${FAILED[*]}"
fi
echo "Installation complete. A reboot is required to apply all changes."
read -p "Reboot now? (y/N): " reboot_choice
if [[ "$reboot_choice" =~ ^[Yy]$ ]]; then
    echo "Rebooting in 5 seconds..."
    sleep 5
    reboot
else
    echo "Please reboot manually when ready."
fi
