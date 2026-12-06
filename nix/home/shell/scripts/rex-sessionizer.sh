#!/usr/bin/env bash

if [[ $# -eq 1 ]]; then
    selected=$1
else
    dirs=()
    for d in @sessionizerDirs@; do
        [[ -d $d ]] && dirs+=("$d")
    done
    (( ${#dirs[@]} > 0 )) || exit 0
    selected=$(find "${dirs[@]}" -mindepth 1 -maxdepth 1 -type d | fzf)
fi

if [[ -z $selected ]]; then
    exit 0
fi

selected_name=$(basename "$selected" | tr . _)

session_id=$(rex ls --json | jq -r --arg name "$selected_name" \
    'first(.sessions[] | select(.label == $name) | .session_id) // empty')

if [[ -z $session_id ]]; then
    session_id=$(rex new "$selected_name" -c "$selected" --json | jq -r '.session_id')
fi

rex do session.select session_id="$session_id"
exit 0
