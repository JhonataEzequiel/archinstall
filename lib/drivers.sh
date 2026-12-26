#!/bin/bash
# drivers.sh — Video driver detection and installation

# ---------------------------------------------------------------------------
# NVIDIA — Hyprland-specific env vars + mkinitcpio
# ---------------------------------------------------------------------------

nvidia_setup() {
    # As variáveis de ambiente do Hyprland são escritas em conf/env.lua
    sudo mkinitcpio -P
}

# ---------------------------------------------------------------------------
# Driver detection and installation
# ---------------------------------------------------------------------------

install_video_drivers() {
    install_pacman "${base_drivers[@]}"

    local GPU_INFO
    GPU_INFO=$(lspci | grep -iE "VGA|3D|Display" || true)
    local HAS_INTEL HAS_AMD
    HAS_INTEL=$(echo "$GPU_INFO"  | grep -i intel  || true)
    HAS_AMD=$(echo   "$GPU_INFO"  | grep -E 'AMD|\[AMD/ATI\]' || true)
    HAS_NVIDIA=$(echo "$GPU_INFO" | grep -i nvidia || true)
    IS_HYBRID=false
    [[ -n "$HAS_NVIDIA" && ( -n "$HAS_INTEL" || -n "$HAS_AMD" ) ]] && IS_HYBRID=true
    export IS_HYBRID

    [[ -n "$HAS_INTEL" ]] && install_pacman "${intel_drivers[@]}"
    [[ -n "$HAS_AMD"   ]] && install_pacman "${amd_drivers[@]}"

    if [[ -n "$HAS_NVIDIA" ]]; then
        # headers de todos os kernels instalados (necessário para o DKMS)
        local k
        for k in /usr/lib/modules/*/pkgbase; do
            install_pacman "$(<"$k")-headers"
        done

        if grep -qE '\b(GK|GF)[0-9]{3}' <<< "$HAS_NVIDIA"; then
            echo "GPU NVIDIA Kepler/Fermi: sem driver atual. Mantendo o nouveau."
            HAS_NVIDIA=""
        elif grep -qE '\b(GM|GP|GV)[0-9]{3}' <<< "$HAS_NVIDIA"; then
            echo "GPU Maxwell/Pascal/Volta: usando o driver legado 580xx (AUR)."
            install_yay "${nvidia_legacy[@]}"
            nvidia_setup
        else
            install_pacman "${nvidia_common_utils[@]}"
            install_pacman "${nvidia_drivers[@]}"
            nvidia_setup
        fi
    fi

    if lspci | grep -i vmware &>/dev/null; then
        install_pacman "${vmware_drivers[@]}"
    fi
}
