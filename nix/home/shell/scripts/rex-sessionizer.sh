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

if grep -qi microsoft /proc/version 2>/dev/null; then
    # rex.exe lives on the Windows PATH, which shells spawned by the rex server
    # (systemd user env) don't have; fall back to its interop path.
    rex_client=$(command -v rex.exe 2>/dev/null || echo /mnt/c/Users/Synthe/AppData/Local/Superlogical/Rex/rex.exe)
    rex_server=(-S wsl)
else
    rex_client=rex
    rex_server=()
fi

session_id=$("$rex_client" "${rex_server[@]}" ls --json | jq -r --arg name "$selected_name" \
    'first(.sessions[] | select(.label == $name) | .session_id) // empty')

if [[ -z $session_id ]]; then
    session_id=$("$rex_client" "${rex_server[@]}" new "$selected_name" -c "$selected" --json | jq -r '.session_id')
fi

"$rex_client" "${rex_server[@]}" do session.select session_id="$session_id"
exit 0
