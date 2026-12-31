#!/usr/bin/env bash
# Print the state of the agents, cards, repositories and usage limits. Reads only.
set -uo pipefail

PROJECTS=${PROJECTS:-$HOME/Projects}

section() { printf '\n## %s\n' "$1"; }

section "Agents"
herdr agent list | jq -r --arg self "${HERDR_PANE_ID:-}" '
    .result.agents[] | select(.pane_id != $self)
    | [.pane_id, .agent_status, .agent, (.name // "-"), .cwd,
       (.tokens | [(.claude_context // .pi_context // .codex_context), .herdboard_card] | map(select(.)) | join(", ") | if . == "" then "-" else . end),
       (.terminal_title_stripped // "-")] | @tsv' |
while IFS=$'\t' read -r pane status kind name cwd info title; do
    printf '\n### %s | %s | %s | %s\n' "$pane" "$status" "$kind" "$title"
    printf 'name: %s | folder: %s | %s\n' "$name" "${cwd/#$HOME/\~}" "$info"
    # Leave out empty lines, input boxes and frames
    text=$(herdr agent read "$pane" --source recent-unwrapped --lines 60 2>/dev/null </dev/null |
        sed $'s/\u00a0/ /g' |
        grep -vE '^[[:space:]]*(❯[[:space:]]*)?$|^[─━▏ ]+$|^[╭╰│]|/clear to (start|save)')
    # Claude Code writes a recap when a chat is idle; it is the shortest summary
    recap=$(awk '/recap:/ { out = ""; on = 1 } /^(─|❯)/ { on = 0 } on { out = out $0 "\n" } END { printf "%s", out }' <<<"$text")
    if [[ -n $recap && $status != working ]]; then
        cut -c1-600 <<<"$recap"
    else
        tail -14 <<<"$text" | cut -c1-400
    fi
done

if command -v herdboard >/dev/null; then
    cards=$(herdboard --json list --view all)
    section "Cards that are active or due in 7 days"
    jq -r --arg soon "$(date -d '+7 days' +%F 2>/dev/null || date -v+7d +%F)" '
        (.boards | map(.columns[]? | select(.done) | .title) | unique) as $done
        | .cards[] | select(.column as $c | $done | index($c) | not)
        | select((.column != "Backlog" and .column != "Todo") or (.due != null and .due <= $soon))
        | [.ref, .board, .column, (.due // "-"), .title] | @tsv' <<<"$cards"
    section "Cards in Backlog and Todo"
    jq -r '
        [.cards[] | select(.column == "Backlog" or .column == "Todo")]
        | group_by(.board)[] | "\(length)\t\(.[0].board)"' <<<"$cards"
fi

section "Repositories with uncommitted or unpushed work (as of the last fetch)"
for dir in "$PROJECTS"/*/; do
    dir=${dir%/}
    [[ -L $dir ]] && continue
    branch=$(git -C "$dir" branch --show-current 2>/dev/null) || continue
    dirty=$(git -C "$dir" status --porcelain | wc -l | tr -d ' ')
    if counts=$(git -C "$dir" rev-list --left-right --count 'HEAD...@{u}' 2>/dev/null); then
        read -r ahead behind <<<"$counts"
        sync="ahead $ahead, behind $behind"
        [[ $dirty == 0 && $ahead == 0 && $behind == 0 ]] && continue
    else
        sync="NO UPSTREAM: this branch is only on this machine"
    fi
    printf '%s\t%s\tuncommitted files: %s\t%s\n' "${dir##*/}" "$branch" "$dirty" "$sync"
done

if command -v omarchy >/dev/null; then
    section "Usage limits"
    omarchy agent account list --json 2>/dev/null | jq -r '
        .[] | .name as $n | .accounts[] | select(.signedIn) | .label as $a | .limits[]
        | "\($n) (\($a))\t\(.label)\t\(.percent * 100 | round)% used\tresets \(.resetsAt)"'
fi
