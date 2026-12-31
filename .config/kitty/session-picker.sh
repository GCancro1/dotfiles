#!/usr/bin/env bash
# Fuzzy-pick a kitty session file and switch to it via goto_session.
set -uo pipefail

list_sessions() {
    local root
    # Dedicated session directories (searched recursively).
    for root in "$HOME/.config/kitty/sessions" "$HOME/.local/share/kitty/sessions"; do
        if [[ -d $root ]]; then
            find "$root" -type f \
                \( -name '*.kitty-session' -o -name '*.kitty_session' -o -name '*.session' \) \
                -print 2>/dev/null
        fi
    done

    # Relocatable session files saved next to projects under $HOME.
    find "$HOME" -maxdepth 4 -type f \
        \( -name '*.kitty-session' -o -name '*.kitty_session' \) \
        -not -path "$HOME/.cache/*" \
        -not -path "$HOME/.local/*" \
        -not -path "$HOME/dotfiles/.git/*" \
        -not -path '*/node_modules/*' \
        -print 2>/dev/null
}

sessions=$(list_sessions | sort -u)
if [[ -z $sessions ]]; then
    echo "No kitty session files found in ~ or ~/.config/kitty/sessions"
    sleep 1.5
    exit 0
fi

# Show paths relative to $HOME; keep the full path as the second fzf field.
entries=()
while IFS= read -r path; do
    [[ -n $path ]] || continue
    entries+=("${path#"$HOME"/}"$'\t'"$path")
done <<< "$sessions"

selection=$(
    printf '%s\n' "${entries[@]}" | fzf \
        --delimiter=$'\t' \
        --with-nth=1 \
        --reverse \
        --prompt='Kitty session> ' \
        --preview='bat --color=always --style=numbers --line-range=:100 -- {2} 2>/dev/null || cat -- {2}' \
        --preview-window='right:60%:wrap'
) || exit 0

[[ -n $selection ]] || exit 0
session_path=${selection#*$'\t'}

# goto_session parses its args like a shell command, so quote the path.
quoted_path=$(printf '%q' "$session_path")
exec kitten @ action goto_session "$quoted_path"
