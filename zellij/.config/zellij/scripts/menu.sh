#!/usr/bin/env bash

set -euo pipefail

items=(
    "Pane: split right"
    "Pane: split down"
    "Tab: new"
    "Tool: btop"
    "Tool: lazygit"
    "Tool: yazi"
    "Tool: pipes"
    "Tool: CNMPlayer"
)

selection="$({ printf '%s\n' "${items[@]}"; } | fzf \
    --height=100% \
    --layout=reverse \
    --border=rounded \
    --no-info \
    --prompt='Zellij > ' \
    --header=$'Ctrl-B key map\n────────────────────────────────────────────────────────\nFocus    h  j  k  l      Split    % / | right   - down\nPanes    ; / o next      Zoom     z             Close x\nTabs     c new           Cycle    n / p / b     Jump  0-9\nTools    H / J / K / L   Scroll   [             Rename ,\nSession  s manager       Detach   d             Tabs   w\nMenu     Space           Cancel   Esc\n────────────────────────────────────────────────────────\nLauncher r right   d down   t tab    b btop\n         l lazygit y yazi   p pipes  m player' \
    --bind 'r:execute(zellij action new-pane right)+abort,d:execute(zellij action new-pane down)+abort,t:execute(zellij action new-tab)+abort,b:execute(zellij run --floating --close-on-exit --name btop -- btop)+abort,l:execute(zellij run --floating --close-on-exit --name lazygit -- lazygit)+abort,y:execute(zellij run --floating --close-on-exit --name yazi -- yazi)+abort,p:execute(zellij run --floating --close-on-exit --name pipes -- pipes.sh)+abort,m:execute(zellij run --floating --close-on-exit --name CNMPlayer -- cnmplayer)+abort' \
    --color='bg:#24273a,bg+:#363a4f,fg:#cad3f5,fg+:#cad3f5,prompt:#8aadf4,pointer:#a6da95,hl:#eed49f,hl+:#eed49f,border:#8aadf4')" || exit 0

case "$selection" in
    "Pane: split right")
        zellij action new-pane right
        ;;
    "Pane: split down")
        zellij action new-pane down
        ;;
    "Tab: new")
        zellij action new-tab
        ;;
    "Tool: btop")
        zellij run --floating --close-on-exit --name btop -- btop
        ;;
    "Tool: lazygit")
        zellij run --floating --close-on-exit --name lazygit -- lazygit
        ;;
    "Tool: yazi")
        zellij run --floating --close-on-exit --name yazi -- yazi
        ;;
    "Tool: pipes")
        zellij run --floating --close-on-exit --name pipes -- pipes.sh
        ;;
    "Tool: CNMPlayer")
        zellij run --floating --close-on-exit --name CNMPlayer -- cnmplayer
        ;;
esac
