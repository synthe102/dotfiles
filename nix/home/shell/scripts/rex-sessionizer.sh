#!/usr/bin/env bash

if [[ $# -eq 1 ]]; then
    selected=$1
else
    selected=$(find ~/code ~/.config -mindepth 1 -maxdepth 1 -type d | fzf)
fi

if [[ -z $selected ]]; then
    exit 0
fi

selected_name=$(basename "$selected" | tr . _)

session_id=$(rex.exe ls --json | jq -r --arg name "$selected_name" \
    'first(.sessions[] | select(.label == $name) | .session_id) // empty')

if [[ -z $session_id ]]; then
    session_id=$(rex.exe new "$selected_name" --shell=none --json -- wsl.exe --cd "$selected" | jq -r '.session_id')
fi

rex.exe do session.select session_id="$session_id"
exit 0
