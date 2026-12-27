set -gx XDG_CACHE_HOME $HOME/.cache
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx XDG_DATA_HOME $HOME/.local/share
set -gx XDG_DESKTOP_DIR $HOME/Desktop
set -gx XDG_DOWNLOAD_DIR $HOME/Downloads
set -gx XDG_DOCUMENTS_DIR $HOME/Documents
set -gx XDG_MUSIC_DIR $HOME/Music
set -gx XDG_PICTURES_DIR $HOME/Pictures
set -gx XDG_VIDEOS_DIR $HOME/Videos

set -gx KUBE_EDITOR nvim
set -gx VISUAL nvim
set -gx EDITOR nvim
set -gx BROWSER firefox
set -gx PAGER delta

set -gx nvm_default_version latest

set -U fish_greeting ""

# Source Multi-function files
source ~/.config/fish/functions/_alias.fish

# Start ssh agent. Omarchy has no ssh_agent function: KeePassXC and the gcr
# agent hold the keys there.
if type -q ssh_agent
    ssh_agent
end

# Starship
function starship_transient_prompt_func
    starship module character
end
starship init fish | source
enable_transience

# bun
set -gx BUN_INSTALL "$HOME/.bun"
set -gx PATH $HOME/.local/bin $PATH

# Directory history; keep the Fish z plugin's commands unchanged.
if type -q zoxide
    zoxide init fish --cmd zx | source
end

# mise pins the homelab tools in mise.toml. Activation puts them on PATH in
# every Fish shell, including the shells that agents start.
if type -q mise
    mise activate fish | source
end
