#!/usr/bin/env bash
# Focus the coordinator agent in Herdr, or start one in ~/Projects.
set -euo pipefail

NAME=coordinator
PROJECTS=${PROJECTS:-$HOME/Projects}

if herdr agent get "$NAME" >/dev/null 2>&1; then
    herdr agent focus "$NAME" >/dev/null
    exit
fi

pane=$(herdr workspace create --cwd "$PROJECTS" --label "$NAME" --focus | jq -er '.result.root_pane.pane_id')
herdr agent start "$NAME" --kind claude --pane "$pane" --timeout 60000 -- --name "$NAME" >/dev/null
herdr agent prompt "$NAME" "/coordinator" >/dev/null
