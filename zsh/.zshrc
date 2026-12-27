# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#   source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
# fi

ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# Powerlevel10k
# zinit ice depth=1; zinit light romkatv/powerlevel10k

# zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab
# zinit light jeffreytse/zsh-vi-mode

# load completions
autoload -U compinit && compinit
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
# [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Keybindings
bindkey '^f' autosuggest-accept
bindkey '\e[1;5C' forward-word
bindkey '\e[1;5D' backward-word

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups


# Nix
# . /home/mihail/.nix-profile/etc/profile.d/nix.sh

# Morrowind
export MORROWIND_PATH='/mnt/bigdrive/SteamLibrary/steamapps/common/Morrowind/'

# zoxide
eval "$(zoxide init --cmd cd zsh)"

# Random PATH
export PATH="$PATH:/home/mihail/.local/bin:/home/mihail/bin:/home/mihail/.cargo/bin"
# Added by ProtonUp-Qt on 19-02-2024 20:40:48
if [ -d "/home/mihail/stl/prefix" ]; then export PATH="$PATH:/home/mihail/stl/prefix"; fi

export EDITOR="nvim"

export SDL_VIDEO_FULLSCREEN_DISPLAY=0
# pnpm
export PNPM_HOME="/home/mihail/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# fzf
source <(fzf --zsh)

# Aliases
alias ls='eza'
alias cat='bat'
alias gg='lazygit'
alias obsidian='ln -sf /run/user/$(id -u)/.flatpak/md.obsidian.Obsidian/xdg-run/.obsidian-cli.sock /run/user/$(id -u)/.obsidian-cli.sock 2>/dev/null; command obsidian'
alias cargo='nice -n 19 cargo'

eval "$(starship init zsh)"
export PATH="$HOME/.npm-global/bin:$PATH"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/home/mihail/.lmstudio/bin"
# End of LM Studio CLI section

eval "$(direnv hook zsh)"
