# >>> Terminal Moderno >>>
# Gerado automaticamente — edite à vontade

# ── Plugins zsh ──────────────────────────────────────────────
# Autosuggestions (sugere comandos em cinza enquanto digita, aceita com →)
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Syntax highlighting (coloriza comandos enquanto digita)
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# fzf-tab: substitui o Tab padrão por fuzzy finder com preview
# Ao apertar Tab, mostra arquivos/diretórios reais com preview
source ~/.zsh/fzf-tab/fzf-tab.plugin.zsh

# Preview de arquivos e diretórios no Tab
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --tree --icons --level=1 --color=always $realpath'
zstyle ':fzf-tab:complete:ls:*' fzf-preview 'eza --icons --color=always $realpath'
zstyle ':fzf-tab:complete:cat:*' fzf-preview 'bat --color=always --style=numbers --line-range=:100 $realpath 2>/dev/null || echo $realpath'
zstyle ':fzf-tab:complete:*:*' fzf-preview 'if [ -d $realpath ]; then eza --tree --icons --level=1 --color=always $realpath; elif [ -f $realpath ]; then bat --color=always --style=numbers --line-range=:100 $realpath 2>/dev/null || file $realpath; fi'

# Visual do fzf-tab
zstyle ':fzf-tab:*' fzf-flags --height=40% --layout=reverse --border
zstyle ':fzf-tab:*' switch-group '<' '>'

# Autosuggestions: priorizar histórico recente
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# ── Prompt (Powerlevel10k) ────────────────────────────────────
# Instant prompt: deve ficar no topo do .zshrc pra zero lag
# (o install.sh adiciona isso automaticamente no topo)
source ~/.zsh/powerlevel10k/powerlevel10k.zsh-theme

# Carregar config do p10k se existir
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ── Navegação inteligente (zoxide) ───────────────────────────
eval "$(zoxide init zsh)"

# ── Histórico com superpoderes (atuin) ───────────────────────
eval "$(atuin init zsh)"

# ── fzf keybindings ──────────────────────────────────────────
# Ctrl+R = busca fuzzy no histórico
# Ctrl+T = busca fuzzy de arquivos
# Alt+C  = busca fuzzy de diretórios
source <(fzf --zsh)

# ── Aliases modernos ─────────────────────────────────────────
alias ls="eza --icons --git"
alias ll="eza -la --icons --git"
alias la="eza -a --icons --git"
alias lt="eza --tree --icons --git --level=2"
alias cat="bat"
alias find="fd"
alias grep="rg"
alias cd="z"

# ── Variáveis de ambiente ────────────────────────────────────
export BAT_THEME="Catppuccin Mocha"
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --icons --level=2 {}'"
export FZF_DEFAULT_COMMAND="fd --type f --hidden --follow --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git"

# <<< Terminal Moderno <<<
