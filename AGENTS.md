# AGENTS.md

Ansible + GNU Stow dotfiles management for Omarchy (Arch Linux) and macOS.

## WHY

Reproducible development environment setup across machines. Ansible handles system packages and configuration; Stow symlinks dotfiles to home directory.

## WHAT

```
bootstrap.yml    # Main playbook - imports all roles with tags
bin/             # Setup scripts
hosts            # Ansible inventory (localhost)
roles/           # Ansible roles: uv, llm, cli, ai_tooling, stow, fonts, sublime
dotfiles/
  omarchy/       # Omarchy-specific configs
  mac/           # macOS-specific configs
  shared/        # Configs that are the same on Omarchy and macOS (not stowed directly; omarchy/ and mac/ packages symlink into it)
```

## HOW

```bash
# Full bootstrap
./bin/setup

# Show help
./bin/setup -h

# Only the sign-in steps that follow a full bootstrap: Dropbox, API keys, GitHub.
# They are in bin/setup because Ansible hides a command's output until it ends.
./bin/setup -s

# Update every tool (the `update` tag), then the system (`omarchy update` or Homebrew)
./bin/setup -u

# Specific roles
./bin/setup -t "fonts,cli"

# Dry-run (preview changes without applying). bin/setup has no --check flag, so run ansible directly:
ansible-playbook bootstrap.yml -i hosts --check --tags "cli" --ask-become-pass
```

When modifying roles:
- Each role follows `tasks/main.yml` and `defaults/main.yml` structure
- Platform-specific tasks go in `tasks/omarchy.yml` or `tasks/mac.yml`. There is no separate Omarchy role
- Ansible reports Omarchy as distribution `Archlinux`
- Do not install a tool twice. On Omarchy, use pacman first and leave out what Omarchy already ships
- A tool that pacman or Homebrew does not manage needs a way to update: give its task the `update` tag. If the task only updates, also add `when: "'update' in ansible_run_tags"`, so a normal run skips it
- See `bootstrap.yml` for available role tags

Prerequisites: `python3` and `uv` (`bin/setup` installs Ansible with uv).

## Testing

This repo has no test suite. Verify changes with the `ansible-playbook ... --check --tags "<roles>"` dry run above.

Ad-hoc scripts to check something are fine, but do not commit them.

## API keys

The playbook never handles API keys. They live in KeePassXC, in a group named `API Keys`, and `api-key load DATABASE` copies them into the system keyring (the default keyring on Omarchy, Keychain on macOS).

- Read a key with `api-key NAME` where it is used, for that one command. Do not export keys from a shell config or write them to a file
- The fish commands and `agent-balances` (the Omarchy Agents panel) call `api-key` directly, Pi calls it from `~/.pi/agent/auth.json`, and llm uses the plugin in `roles/llm/files/llm-keyring`
- Older clones may still have a `secrets.yml`. Nothing reads it; never commit it

## Agent temp files

On Omarchy `/tmp` is in memory, so Claude Code, pi and Codex put their temp files in `~/.cache/agent-tmp` on disk. Other programs still use `/tmp`. macOS needs none of this.

- Three files under `dotfiles/omarchy/` set the folder: `claude/.claude/settings.json`, `codex/.codex/config.toml` and `pi/.pi/agent/temp-dir.json` (read by the `temp-dir` extension in the pi-extensions repo). Change all three together with the rule below
- `agents/.config/user-tmpfiles.d/agent-tmp.conf` makes the folder at login and deletes files with no change for 7 days
- Keep the path short. `/home/natekift/.cache/agent-tmp/claude-1000` has 43 bytes; above 44, child processes of Claude Code can go back to `/tmp`
- The Codex `config.toml` is a separate file for each platform, because the path differs. macOS uses `dotfiles/shared/codex/config.toml`. Make a change for both platforms in both files

## Secret scanning

Gitleaks scans every push and pull request in CI (`.github/workflows/ci.yml`), using `.gitleaks.toml`. Run `pre-commit install` once per clone to scan staged changes before each commit. The `cli` role installs `gitleaks` and `pre-commit`.

## Linting

CI and pre-commit also run `yamllint --strict` (settings in `.yamllint`) and `ansible-lint` (settings in `.ansible-lint`). `mise.toml` pins both for this repo and CI, and the `cli` role installs them. Run them locally before you commit:

```bash
mise exec -- yamllint --strict .
mise exec -- ansible-lint
```

Keep Ansible out of `mise.toml`: the playbook installs mise on macOS, so it has to run without it. mise refuses to run its tools in a clone that it does not trust, `uv` included. `bin/setup` trusts the clone first; without it, run `mise trust`.

Use fully qualified module names (`ansible.builtin.file`, not `file`) and `true`/`false` for booleans. `.ansible-lint` skips some rules on purpose; read its comments before you add to the list.

## Stow Management

Dotfiles are symlinked via GNU Stow, but **managed through Ansible** (not run manually). The `stow` role:
1. Installs stow via package manager (pacman/homebrew)
2. Auto-discovers all directories under `dotfiles/omarchy/` or `dotfiles/mac/`
3. Runs `stow -t ~ <package>` for each directory automatically

On Omarchy the role first runs `roles/stow/files/replace_defaults.sh`, which overwrites any real file in the way with a link, so the repo always wins. Copy a change into the repo before a run if you want to keep it. It leaves a real folder that differs from the package, and Stow then stops and names it.

An Omarchy update can also swap a link for a changed file. The after-update hook `sync-dotfiles` (in the `omarchy` package) copies such a change into the repo and restores the link, so review `git diff` after `omarchy update`. It never commits.

This means adding a new dotfile package only requires creating the directory - Ansible will stow it on the next run.
