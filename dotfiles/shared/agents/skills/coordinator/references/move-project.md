# Move a project folder and its chat

Claude Code stores chat history by folder path, so a chat does not follow a renamed folder by itself. A running chat also cannot restart itself. The chat does steps 1 to 4, and the coordinator does the rest.

`OLD` and `NEW` are the full project paths. The history folder is `~/.claude/projects/` plus the path with each `/` and `.` changed to `-`, for example `-home-me-Projects-app`.

## The project's chat

Send these steps as one prompt. Tell the chat not to exit and not to remove the links.

1. Finish and commit the current work. Stop every test, build and server that runs in `OLD`.
2. Check that `NEW` and its history folder do not exist. Find what uses the old path: tracked files, ignored files such as `.venv` and Git hooks, memory files, services and desktop entries.
3. Move `OLD` to `NEW`, and move the history folder. Leave a symbolic link at each old path, so that the running chat keeps working.
4. Repair what held the old path (rebuild `.venv`, install the Git hooks again, trust the folder in mise). Run the checks from `NEW` and report.

## The coordinator

5. Verify the report: both folders are at the new path, `git status` is clean, and no other process works in the old path.
6. Note the session ID from `herdr agent get <pane>`. Then send `/exit` with `herdr agent prompt`, and wait until the process ends.
7. Start it again in the same pane: `herdr pane run <pane> "cd NEW; and claude --resume <session-id>"`. The login shell is fish.
8. Claude Code asks if it can trust the new folder. That is the user's answer. Wait for it.
9. Check that the chat has the same session ID and its history. Rename the workspace with `herdr workspace rename`.
10. Run `herdboard --json -C NEW list`, which also updates the path that herdboard keeps.
11. Remove the two links with `rm` and no `/` at the end, after `[ -L <link> ]` confirms that each is a link.

The board name comes from the GitHub repository, not from the folder, so it does not change.
