# ----------------------------------------
# Environment Variables
# ----------------------------------------
export ZSH="$HOME/.zsh"
export EDITOR="/usr/bin/nvim"
export TERMINAL="/usr/bin/kitty"
export HISTFILE="$ZSH/.zsh_history"
export HISTSIZE=10000
export SAVEHIST=10000
export NODE_OPTIONS="--disable-warning=ExperimentalWarning"
export PNPM_HOME="$HOME/.local/share/pnpm"
export ANDROID_HOME="$HOME/Android/Sdk"
export PYENV_ROOT="$HOME/.pyenv"
export SDKMAN_DIR="$HOME/.sdkman"
export GOBIN="$HOME/go/bin"
export VCPKG_ROOT="$HOME/.local/share/vcpkg"

# Add custom paths
export PATH="$PNPM_HOME:$PATH"
export PATH="$PATH:$ANDROID_HOME/emulator:$ANDROID_HOME/tools:$ANDROID_HOME/tools/bin:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$HOME/Applications/:$HOME/dotfiles/Scripts/"
export PATH="$GOBIN:$PATH"

# Deno environment
[ -f "$HOME/.deno/env" ] && . "$HOME/.deno/env"

# ----------------------------------------
# History Options
# ----------------------------------------
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS

# ----------------------------------------
# Aliases
# ----------------------------------------
alias l="eza -lah"
alias li="eza -lah --icons"
alias n="nvim"
alias n2="NVIM_APPNAME='nvim2' nvim"
alias t="tmux"
alias tkill="tmux kill-server"
alias ta="tmux attach -t"
alias h="herdr"
alias hkill="herdr server stop"
alias tx="tmuxinator"
alias nf="nvim ./"
alias ls="eza"
alias gpus='lspci -k | grep -A 2 -E "(VGA|3D)"'
alias clera="clear"
alias update='yay -Syu --disable-download-timeout'
alias storage="df -h -x tmpfs -x devtmpfs"
alias py='python3'
alias fixgpgme='sudo rm -r /var/lib/pacman/sync/'
alias yt-dlp-aria="yt-dlp --downloader aria2c --downloader-args '-c -j 3 -x 3 -s 3 -k 1M'"
alias q="yay -Qi"
alias i="yay -S"
alias s='yay -Ss'
alias yeet='yay -R'
alias lg='lazygit'
alias reloadwaybar='killall -SIGUSR2 waybar'
alias tsl='sudo -E timeshift-launcher'
alias ff='clear && fastfetch'
alias searchfont='fc-list | rg -i'
alias resetaudio='systemctl --user restart wireplumber pipewire pipewire-pulse'
alias oc='opencode'
alias condaan='source /opt/miniconda3/etc/profile.d/conda.sh && conda'
alias napalm='rm -rf .next && npm run dev'

# ----------------------------------------
# Functions
# ----------------------------------------

function countdown() {
    termdown $1 && play -q -n synth 5 sin 100-1000
}

function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

function dls() {
    du -h --max-depth=1 "$@" | sort -h
}

function tx-sessions() {
    zle -I 

    local config_dir="${TMUXINATOR_CONFIG:-$HOME/.config/tmuxinator}"
    [[ ! -d "$config_dir" ]] && config_dir="$HOME/.tmuxinator"

    local project
    project=$(fd -e yml -e yaml --max-depth 1 . "$config_dir" --format '{/.}' | fzf --height 40% --reverse --border-label ' tmuxinator ' --border --prompt '⚡  ')
    
    if [[ -n "$project" ]]; then
        # Push the actual command to the interactive shell prompt and execute it directly
        BUFFER="tmuxinator start ${project}"
        zle accept-line
    else
        zle reset-prompt
    fi
}
zle -N tx-sessions
bindkey -M emacs '\es' tx-sessions
bindkey -M vicmd '\es' tx-sessions
bindkey -M viins '\es' tx-sessions
bindkey -v

# ----------------------------------------
# Completion System Setup (Optimized)
# ----------------------------------------

# Add zsh-completions and system completions to fpath
fpath=(
    $ZSH/plugins/zsh-completions/src
    /usr/share/zsh/site-functions
    /usr/share/zsh/functions/Completion
    $fpath
)

# Disable compfix security checks (optional, but speeds up)
ZSH_DISABLE_COMPFIX=true

# Only regenerate compdump if older than 1 day
autoload -Uz compinit
if [[ ! -f ${ZDOTDIR:-$HOME}/.zcompdump || ${ZDOTDIR:-$HOME}/.zcompdump -ot /bin/date ]]; then
    compinit -C
else
    compinit -C
fi

# Completion styles
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' # Case-insensitive matching
zstyle ':completion:*' menu select                        # Interactive menu selection
zstyle ':completion:*' completer _complete _match _approximate
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:approximate:*' max-errors 1 numeric

# ----------------------------------------
# Plugin Sourcing (after compinit)
# ----------------------------------------

# Fast syntax highlighting (keep at end)
source /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh

# Autosuggestions
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
bindkey '^ ' autosuggest-accept

# FZF plugin (from Oh-My-Zsh)
[ -f "$ZSH/plugins/fzf.plugin.zsh" ] && source "$ZSH/plugins/fzf.plugin.zsh"

# ----------------------------------------
# Python venv auto-activation
# ----------------------------------------
python_venv() {
    if [[ -d ./.venv ]]; then
        MYVENV=./.venv
    elif [[ -d ./env ]]; then
        MYVENV=./env
    else
        MYVENV=""
    fi

    # If a venv was found, activate it
    if [[ -n "$MYVENV" ]]; then
        source "$MYVENV/bin/activate" >/dev/null 2>&1
    # If no venv exists but one is currently active, deactivate it
    elif [[ -n "$VIRTUAL_ENV" ]]; then
        deactivate >/dev/null 2>&1
    fi
}
autoload -U add-zsh-hook
add-zsh-hook chpwd python_venv

# ----------------------------------------
# Prompt, Fuzzy Finder, Atuin, Zoxide, etc.
# ----------------------------------------
eval "$(zoxide init zsh)"
eval "$(oh-my-posh init zsh --config $HOME/.config/ohmyposh/ajb_negligible.toml)"
source <(fzf --zsh)
eval "$(atuin init zsh)"

# ----------------------------------------
# Node, FNM, Pyenv, SDKMAN, etc.
# ----------------------------------------

# eval "$(fnm env --use-on-cd --shell zsh)"

# Pyenv
# if command -v pyenv >/dev/null 2>&1; then
#     export PATH="$PYENV_ROOT/bin:$PATH"
#     eval "$(pyenv init -)"
# fi

# SDKMAN
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# Turso
export PATH="$PATH:/home/alan/.turso"

# Vite+ bin (https://viteplus.dev)
. "$HOME/.vite-plus/env"

# ZVM
export PATH="${XDG_DATA_HOME:-$HOME/.local/share}/zvm/bin:$HOME/.zvm/bin:$PATH"
eval "$(zvm env --shell zsh --use-on-cd)"
