# Ensure PATH includes user binaries (global unique flag so reloads preserve PATH)
typeset -gU path
export PATH="$HOME/bin:$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# History Configuration
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY          # Write timestamp in history
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicate entries first
setopt HIST_IGNORE_DUPS          # Don't record duplicate entry
setopt HIST_IGNORE_SPACE         # Don't record lines starting with a space
setopt HIST_VERIFY               # Don't execute immediately upon history expansion
setopt SHARE_HISTORY             # Share history across sessions
setopt INTERACTIVE_COMMENTS      # Allow comments even in interactive shells

# Fast Cached Completion System (~10ms)
autoload -Uz compinit
if [ -n "$(find "${ZDOTDIR:-$HOME}/.zcompdump" -mtime -1 2>/dev/null)" ]; then
  compinit -C
else
  compinit
fi

# Load Git Aliases (Standalone, 100% compatible with Oh My Zsh git plugin)
[ -f "$HOME/.zsh_git_aliases" ] && source "$HOME/.zsh_git_aliases"

# Optional: Load autosuggestions & syntax-highlighting if installed
[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ] && source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# User Aliases
alias zshconfig="nvim ~/dotfiles/zsh/.zshrc"
alias fishconfig="nvim ~/dotfiles/fish/.config/fish/config.fish"
alias nvimconfig="nvim ~/dotfiles/nvim/.config/nvim/init.lua"
alias doomconfig="nvim ~/dotfiles/doom/.config/doom/config.el"
alias tmuxconfig="nvim ~/dotfiles/tmux/.tmux.conf"
alias sshconfig="nvim ~/.ssh/config"
alias sourcez="source ~/.zshrc"
alias v="nvim"
alias icogni-zsh="fc -p"

projs() {
  local target
  target="$(fd . --type directory -d=5 ~/ghq/ 2>/dev/null | fzf)"
  [ -n "$target" ] && cd "$target"
}
allFolders() {
  local target
  target="$(fd . --type directory -d=3 ~ 2>/dev/null | fzf)"
  [ -n "$target" ] && cd "$target"
}
folders() {
  local target
  target="$(fd --type directory -d=3 2>/dev/null | fzf)"
  [ -n "$target" ] && cd "$target"
}
ff() {
  local target
  target="$(fzf)"
  [ -n "$target" ] && nvim "$target"
}

# eza aliases (only if eza is installed)
if command -v eza >/dev/null 2>&1; then
  alias ls="eza -aG --color=always --group-directories-first --icons"
  alias ll="eza -al --color=always --group-directories-first --icons"
  alias la="eza -l --color=always --group-directories-first --icons"
  alias lt="eza -aT --color=always --group-directories-first --icons"
  alias l="eza -lah --color=always --group-directories-first --icons"
  alias tree="eza --tree -g"
  alias lr="eza -aR --color=always --group-directories-first --icons"
fi
alias srcvenv="source venv/bin/activate"

# rust aliases
alias cr="cargo run"

# Linux Desktop & Window Manager Configs
alias kittyconfig="nvim ~/dotfiles/kitty/.config/kitty/kitty.conf"
alias i3config="nvim ~/dotfiles/i3/.config/i3/config"
alias polybarconfig="nvim ~/dotfiles/polybar/.config/polybar/config.ini"
alias picomconfig="nvim ~/dotfiles/picom/.config/picom/picom.conf.main"
alias sxhkdrc="nvim ~/dotfiles/sxhkd/.config/sxhkd/sxhkdrc"
alias tlpconfig="sudo nvim /etc/tlp.conf"
alias ex="dolphin &"

# Linux System & Power Management
alias sus="systemctl suspend"
alias pow="poweroff"
alias reb="reboot"
alias hib="sudo systemctl hibernate"
alias update-grub="sudo grub-mkconfig -o /boot/grub/grub.cfg"
alias install-grub-efi="sudo grub-install --target=x86_64-efi --efi-directory=/boot/efi"

# Arch pacman & paru
alias sps="sudo pacman -S "
alias spsy="sudo pacman -Sy "
alias spsyy="sudo pacman -Syy "
alias psyy="paru -Syy "
alias psy="paru -Sy "
alias pr="paru -R "
alias prns="paru -Rns "
alias yprns="yes|paru -Rns "
alias ysfzf="paru -Slq | fzf --multi --preview 'paru -Si {1}' | xargs -ro paru -Syy"
alias prfzf="pacman -Qq | fzf --multi --preview 'pacman -Qi {1}' | xargs -ro sudo pacman -Rnsc"
alias clean="yes|sudo pacman -Scc && yes|paru -Scc && yes|sudo pacman -Rns \$(pacman -Qtdq)"

# Arch Mirrors & Keys
alias mirror="sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/mirrorlist"
alias mirrord="sudo reflector --latest 50 --number 20 --sort delay --save /etc/pacman.d/mirrorlist"
alias mirrors="sudo reflector --latest 50 --number 20 --sort score --save /etc/pacman.d/mirrorlist"
alias mirrora="sudo reflector --latest 50 --number 20 --sort age --save /etc/pacman.d/mirrorlist"
alias archlinx-fix-keys="sudo pacman-key --init && sudo pacman-key --populate archlinux && sudo pacman-key --refresh-keys"
alias gpg-check="gpg2 --keyserver-options auto-key-retrieve --verify"
alias gpg-retrieve="gpg2 --keyserver-options auto-key-retrieve --receive-keys"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
if [[ ":$PATH:" != *":$PNPM_HOME:"* ]]; then
  export PATH="$PNPM_HOME:$PATH"
fi
[ -d "$HOME/.local/share/pnpm/bin" ] && export PATH="$HOME/.local/share/pnpm/bin:$PATH"

# bun
export BUN_INSTALL="$HOME/.bun"
[ -d "$BUN_INSTALL/bin" ] && export PATH="$BUN_INSTALL/bin:$PATH"

# fzf keybindings & completion
command -v fzf >/dev/null 2>&1 && source <(fzf --zsh)

# Prompt (use pure if available in $prompt_themes, otherwise clean two-line prompt so long paths stay above the arrow)
autoload -Uz promptinit && promptinit
if (( ${prompt_themes[(Ie)pure]} )); then
  prompt pure
else
  PROMPT=$'%F{blue}%~%f\n%F{magenta}❯%f '
fi

# initialize zoxide if installed
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# initialize linuxbrew if present
if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Node.js & NVM Fast Path (~0.5ms resolution, zero slow framework overhead)
if [ -d "$HOME/.nvm/versions/node" ]; then
  _nvm_node_dirs=( "$HOME"/.nvm/versions/node/*(N/om[1]) )
  if [ -n "$_nvm_node_dirs" ] && [ -d "$_nvm_node_dirs/bin" ]; then
    export PATH="$_nvm_node_dirs/bin:$PATH"
  fi
fi

# Lazy-load NVM CLI (only executes heavy nvm.sh when 'nvm' command is run)
export NVM_DIR="$HOME/.nvm"
_load_nvm() {
  unset -f nvm 2>/dev/null
  local nvm_prefix="/home/linuxbrew/.linuxbrew/opt/nvm"
  [ -d "$nvm_prefix" ] || nvm_prefix="/usr/share/nvm"
  [ -s "$nvm_prefix/nvm.sh" ] && \. "$nvm_prefix/nvm.sh"
  [ -s "$nvm_prefix/etc/bash_completion.d/nvm" ] && \. "$nvm_prefix/etc/bash_completion.d/nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
}
nvm() { _load_nvm; nvm "$@"; }

# SDKMAN
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
if [ -d "$PYENV_ROOT/bin" ]; then
  export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init --path)"
fi

# tmux-sessionizer stuff
bindkey -s ^f "tmux-sessionizer\n"
bindkey -s '\eh' "tmux-sessionizer -s 0\n"
bindkey -s '\et' "tmux-sessionizer -s 1\n"
bindkey -s '\en' "tmux-sessionizer -s 2\n"
bindkey -s '\es' "tmux-sessionizer -s 3\n"
alias tmux="tmux -u"
alias cleartmux="tmux clearhist"

# Reload ~/.zshrc across all active interactive zsh shells via `reloadzsh`
typeset -g _ZSH_PID_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh-pids"
if [[ -o interactive ]]; then
  mkdir -p "$_ZSH_PID_DIR" 2>/dev/null
  : > "$_ZSH_PID_DIR/$$"
  TRAPUSR1() {
    source ~/.zshrc
    { zle && zle reset-prompt; } 2>/dev/null || true
  }
  _zsh_cleanup_pid() {
    rm -f "$_ZSH_PID_DIR/$$" 2>/dev/null
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook zshexit _zsh_cleanup_pid
fi

reloadzsh() {
  local pid_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh-pids"
  local count=1 pidfile pid pane_id pane_pid pane_cmd
  for pidfile in "$pid_dir"/*(N); do
    pid="${pidfile:t}"
    [[ "$pid" == "$$" ]] && continue
    if kill -0 "$pid" 2>/dev/null && ps -p "$pid" -o comm= 2>/dev/null | grep -qE 'zsh$'; then
      kill -USR1 "$pid" 2>/dev/null && ((count++))
    else
      rm -f "$pidfile" 2>/dev/null
    fi
  done

  if command -v tmux >/dev/null 2>&1 && tmux list-sessions >/dev/null 2>&1; then
    while read -r pane_id pane_pid pane_cmd; do
      [[ "$pane_cmd" == "zsh" ]] || continue
      [[ "$pane_pid" == "$$" ]] && continue
      if [[ ! -f "$pid_dir/$pane_pid" ]]; then
        tmux send-keys -t "$pane_id" 'source ~/.zshrc' Enter 2>/dev/null && ((count++))
      fi
    done < <(tmux list-panes -a -F '#{pane_id} #{pane_pid} #{pane_current_command}' 2>/dev/null)
  fi

  source ~/.zshrc
  echo "Reloaded ~/.zshrc in $count active zsh shell(s)."
}

# go path
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
