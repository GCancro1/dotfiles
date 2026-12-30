#!/usr/bin/env bash
# ============================================
# System-wide local speech-to-text dictation
# ============================================
# Stack: Voxtype 2 + Cohere Transcribe 2.0 Q8_0 GGUF on Vulkan (NVIDIA GPU).
# Press SUPER+P to start recording, press again to transcribe and type at the cursor in any app.
# Fully offline after the one-time model download.
#
# Idempotent: safe to re-run. Usage:
#   bash ~/dotfiles/scripts/setup_dictation.sh
#
# Config lives in ~/dotfiles/.config/voxtype/config.toml (stowed to ~/.config/voxtype)
# Service unit lives in ~/dotfiles/.config/systemd/user/voxtype.service
# Hyprland bind lives in ~/dotfiles/.config/hypr/hyprland/keybinds.conf

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
MODEL="cohere-transcribe-2.0-Q8_0.gguf"
MODEL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/voxtype/models"

say()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
die()  { printf '  \033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

# --- 0. Preconditions ---
command -v pacman >/dev/null || die "This script is for Arch-based systems (pacman not found)."
[ -d "$DOTFILES_DIR" ] || die "Dotfiles repo not found at $DOTFILES_DIR"

# --- 1. Stow config (so ~/.config/voxtype exists) ---
say "Stowing dotfiles config"
if [ -e "$HOME/.config/voxtype/config.toml" ]; then
    ok "~/.config/voxtype already linked"
else
    (cd "$DOTFILES_DIR" && stow --restow .)
    ok "Stowed $DOTFILES_DIR"
fi

# --- 2. Packages ---
say "Installing packages"
REPO_PKGS=(wtype libnotify wl-clipboard vulkan-icd-loader)
missing_repo=()
for pkg in "${REPO_PKGS[@]}"; do
    pacman -Q "$pkg" >/dev/null 2>&1 || missing_repo+=("$pkg")
done
if ((${#missing_repo[@]})); then
    sudo pacman -S --needed --noconfirm "${missing_repo[@]}"
    ok "Installed: ${missing_repo[*]}"
else
    ok "Repo packages already installed"
fi

if ! pacman -Q voxtype-bin >/dev/null 2>&1; then
    if command -v yay >/dev/null 2>&1; then
        yay -S --needed --noconfirm voxtype-bin
    elif command -v paru >/dev/null 2>&1; then
        paru -S --needed --noconfirm voxtype-bin
    else
        die "Need yay or paru to install AUR package voxtype-bin"
    fi
    ok "Installed: voxtype-bin"
else
    ok "voxtype-bin already installed"
fi

command -v voxtype >/dev/null 2>&1 || die "voxtype not found on PATH after install"
ok "voxtype: $(voxtype --version)"
command -v wtype >/dev/null 2>&1 || die "wtype not found on PATH after install"

# --- 3. Model (one-time download, ~2.4 GB) ---
say "Model: $MODEL"
if [ -f "$MODEL_DIR/$MODEL" ]; then
    ok "Model already downloaded ($MODEL_DIR/$MODEL)"
else
    voxtype setup --download --model "$MODEL"
    [ -f "$MODEL_DIR/$MODEL" ] || die "Model download did not produce $MODEL_DIR/$MODEL"
    ok "Model downloaded"
fi

# --- 4. Validate config selection (no model load / no audio) ---
say "Validating engine/model/backend selection"
voxtype config validate-selection

# --- 5. systemd user service ---
say "Enabling Voxtype user service"
systemctl --user daemon-reload
systemctl --user enable voxtype.service
systemctl --user restart voxtype.service
sleep 1
if systemctl --user is-active --quiet voxtype.service; then
    ok "voxtype.service active"
else
    warn "voxtype.service is not active; check: journalctl --user -u voxtype -n 50"
fi

# --- 6. Reload Hyprland keybinds (if running) ---
if command -v hyprctl >/dev/null 2>&1 && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    say "Reloading Hyprland config"
    hyprctl reload >/dev/null
    ok "Hyprland reloaded (SUPER+P = toggle dictation)"
fi

say "Done"
cat <<EOF

Dictation is ready:
  SUPER+P   start recording   speak   SUPER+P again -> text is typed at the cursor in any app.

Useful commands:
  voxtype info accel                    # confirm Vulkan GPU is in use
  voxtype doctor                        # health check
  voxtype setup calibrate               # benchmark models on your mic/voice
  voxtype configure                     # interactive config TUI
  systemctl --user restart voxtype      # after config changes
  journalctl --user -u voxtype -f       # logs

Config:  ~/.config/voxtype/config.toml  (edit ~/dotfiles/.config/voxtype/config.toml)
Model:   $MODEL_DIR/$MODEL
EOF
