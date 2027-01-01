<p align="center">
  <img src="previews/title.svg" alt="Dotfiles" width="640" height="96">
</p>

## table of contents
 - [introduction](#dotfiles)
 - [tools](#tools)
 - [installation](#installation)
 - [license](#license)


# Dotfiles

> _"This is my dotfiles. There are many others like it, but this one is mine. My dotfiles is my best friend. It is my life. I must master it as I must master my life. Without me, my dotfiles is useless. Without my dotfiless, I am useless."_

Ansible is used to drive the management of my dotfiles as I am often setting up new development VM's in my homelab.

Ansible and Stow make up the underlying of this repository and how my dotfiles are deployed. Every package directory in `dotfiles/omarchy` (or `dotfiles/mac` on macOS) is stowed by the `stow` role, so after the first ansible run each config is symlinked into `~`. Configs used on both platforms live in `dotfiles/shared`, and the per-platform packages symlink into it.

[Omarchy](https://omarchy.org) is the primary target: pacman installs the packages. macOS is also supported: Homebrew installs the packages and casks.

## Tools

The important stuff:

Desktop (Omarchy)
- Hyprland
- Omarchy shell
- KeePassXC (also the SSH agent)

Terminal
- Alacritty (macOS)
- Ghostty
- Fish Shell
- Starship
- Yazi
- gurk (Omarchy), a Signal client. Images, videos and audio files that it saves are deleted after 7 days

Editors
- Sublime Text (macOS)

AI tooling
- Claude Code
- Codex
- Pi
- `signal-chat` (Omarchy), which lets agents read and send Signal messages in the chats on a list. Each chat sends without asking, or asks for your password. The keys belong to a separate Linux account that agents cannot open. Set it up with `signal-chat link`, then `signal-chat allow`
- Herdr, plus the plugins from [herdr-extensions](https://github.com/nulluminati/herdr-extensions)
- Hunk
- llm

The full package lists are much longer, see [CLI Tools](https://github.com/nulluminati/dotfiles-ansible/blob/main/roles/cli/defaults/main.yml) and [AI Tooling](https://github.com/nulluminati/dotfiles-ansible/blob/main/roles/ai_tooling/defaults/main.yml).

Font is Hack Nerd Font.

## Installation
⚠️ Do NOT run the setup script if you do not fully understand what this project does ⚠️

Prerequisites: `python3` and [uv](https://docs.astral.sh/uv/). The setup script installs Ansible if it is missing, with pacman on Omarchy and uv on macOS.

Keep the Dropbox password and its recovery code somewhere other than KeePassXC, or keep a copy of the database on a USB drive. The database lives in Dropbox, so a new machine can't open one without the other.

1. Clone this repo over HTTPS and run `./bin/setup`. After the playbook, it asks for these sign-ins and skips any that are done:
   - Dropbox, in the browser. It then waits for `~/Dropbox/Passwords.kdbx`. Type a path to use another copy, or `skip`. On macOS the script doesn't install or start Dropbox, so type the path
   - the KeePassXC password, to copy the API keys into the system keyring
   - GitHub, in the browser. KeePassXC opens first, so the password is at hand. The `gh` extensions install after this
2. Sign in to Claude Code, Codex and Pi

Run `./bin/setup -s` to repeat only the sign-ins.

The API keys come from a KeePassXC group named `API Keys` with one entry per key: the title is the key's name (`zai`, `synthetic`, `openai`, ...) and the password is the key. When a key changes, run `api-key load ~/Dropbox/Passwords.kdbx`.

To see what differs between two copies of the database, run `keepass-diff OLD.kdbx NEW.kdbx`. It changes nothing and never prints passwords.

### Updates

`./bin/setup -u` updates everything: first the tools from uv, bun, Fisher, the `gh` extensions, agent skills, `llm` plugins and the Herdr and Hunk plugins, then the system with `omarchy update` (Homebrew on macOS). The clones of `herdr-extensions`, `herdboard` and `pi-extensions` stay as they are, so pull those yourself.

### Single roles

Individual roles can be run with tags: `./bin/setup -t "fonts,cli"`. Run `./bin/setup -h` for help.

`bin/setup` has no dry-run flag. To preview changes, run Ansible directly:

```bash
ansible-playbook bootstrap.yml -i hosts --check --tags "cli" --ask-become-pass
```

### Homelab toolchain

The `cli` role installs `sops` on Omarchy, which already ships `mise`.

The homelab repo pins its own tools in `mise.toml`. Fish activates `mise` on start, so the pinned tools are on PATH in every Fish shell. Install them for the homelab repo by hand:

```bash
cd ~/Projects/homelab
mise trust
mise install
```

## License
<p align="center">
	<img src="https://kopimi.com/wp-content/uploads/2023/04/kopimi_text.gif" alt="Kopimi Logo" align="center" width="450">
</p>
<p align="center">
  <a href="https://kopimi.com/">✨ kopimi ✨</a>
</p>
<p align="center">
  I encourage you to fork, modify, change, share, or do whatever you want with this repository! Have fun!
</p>
