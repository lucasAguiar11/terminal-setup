#!/bin/bash
# =============================================================================
# Terminal Moderno - Script de Instalação (macOS + zsh)
# =============================================================================
# Instala: Powerlevel10k, zsh-autosuggestions, fzf-tab,
#          zsh-syntax-highlighting, fzf, zoxide, atuin, eza, bat, fd, ripgrep
# =============================================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; }

# --- Verificar Homebrew ---
if ! command -v brew &> /dev/null; then
    error "Homebrew não encontrado. Instale em https://brew.sh"
    exit 1
fi
info "Homebrew encontrado"

# --- Instalar pacotes ---
PACKAGES=(
    zsh-autosuggestions
    zsh-syntax-highlighting
    fzf
    zoxide
    atuin
    eza
    bat
    fd
    ripgrep
)

echo ""
echo "Instalando pacotes..."
echo ""

for pkg in "${PACKAGES[@]}"; do
    if brew list "$pkg" &> /dev/null; then
        info "$pkg já instalado"
    else
        echo -n "  Instalando $pkg... "
        if brew install "$pkg" &> /dev/null; then
            info "$pkg instalado"
        else
            error "Falha ao instalar $pkg"
        fi
    fi
done

# --- Instalar fzf-tab (Tab completion com fuzzy finder) ---
FZF_TAB_DIR="${HOME}/.zsh/fzf-tab"
if [ -d "$FZF_TAB_DIR" ]; then
    info "fzf-tab já instalado"
else
    echo -n "  Instalando fzf-tab... "
    mkdir -p "${HOME}/.zsh"
    if git clone --depth 1 https://github.com/Aloxaf/fzf-tab "$FZF_TAB_DIR" &> /dev/null; then
        info "fzf-tab instalado"
    else
        error "Falha ao instalar fzf-tab"
    fi
fi

# --- Instalar Powerlevel10k ---
P10K_DIR="${HOME}/.zsh/powerlevel10k"
if [ -d "$P10K_DIR" ]; then
    info "powerlevel10k já instalado"
else
    echo -n "  Instalando powerlevel10k... "
    if git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR" &> /dev/null; then
        info "powerlevel10k instalado"
    else
        error "Falha ao instalar powerlevel10k"
    fi
fi

# --- Desinstalar starship se existir (substituído pelo p10k) ---
if brew list starship &> /dev/null; then
    brew uninstall starship &> /dev/null
    info "starship removido (substituído pelo powerlevel10k)"
fi
rm -f "$HOME/.config/starship.toml"

# --- Desinstalar zsh-autocomplete se existir (substituído pelo fzf-tab) ---
if brew list zsh-autocomplete &> /dev/null; then
    brew uninstall zsh-autocomplete &> /dev/null
    info "zsh-autocomplete removido (substituído pelo fzf-tab)"
fi

# --- Configurar fzf keybindings ---
if [ -f "$(brew --prefix)/opt/fzf/install" ]; then
    echo ""
    warn "Configurando keybindings do fzf (Ctrl+R, Ctrl+T, Alt+C)..."
    "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc --no-bash --no-fish
    info "fzf keybindings configurados"
fi

# --- Instalar fonte MesloLGS NF (necessária pro p10k) ---
FONT_DIR="$HOME/Library/Fonts"
FONT_BASE="https://github.com/romkatv/powerlevel10k-media/raw/master"
FONTS=(
    "MesloLGS%20NF%20Regular.ttf"
    "MesloLGS%20NF%20Bold.ttf"
    "MesloLGS%20NF%20Italic.ttf"
    "MesloLGS%20NF%20Bold%20Italic.ttf"
)
FONT_INSTALLED=true
for font in "${FONTS[@]}"; do
    decoded=$(printf '%b' "${font//%/\\x}")
    if [ ! -f "$FONT_DIR/$decoded" ]; then
        FONT_INSTALLED=false
        break
    fi
done

if [ "$FONT_INSTALLED" = true ]; then
    info "Fonte MesloLGS NF já instalada"
else
    echo -n "  Instalando fonte MesloLGS NF... "
    for font in "${FONTS[@]}"; do
        decoded=$(printf '%b' "${font//%/\\x}")
        curl -fsSL "$FONT_BASE/$font" -o "$FONT_DIR/$decoded" 2>/dev/null
    done
    info "Fonte MesloLGS NF instalada"
    warn "Configure a fonte no terminal: Preferences → Profiles → Font → MesloLGS NF"
fi

# --- Backup e configuração do .zshrc ---
ZSHRC="$HOME/.zshrc"
BACKUP="$HOME/.zshrc.backup.$(date +%Y%m%d_%H%M%S)"

if [ -f "$ZSHRC" ]; then
    cp "$ZSHRC" "$BACKUP"
    info "Backup do .zshrc salvo em $BACKUP"
fi

# Verificar se o bloco já foi adicionado (se existir, substitui)
if grep -q "# >>> Terminal Moderno >>>" "$ZSHRC" 2>/dev/null; then
    sed -i '' '/# >>> Terminal Moderno >>>/,/# <<< Terminal Moderno <<</d' "$ZSHRC"
    info "Bloco anterior removido (será substituído)"
fi

# Adicionar instant prompt no topo do .zshrc (p10k exige isso)
P10K_INSTANT='# Enable Powerlevel10k instant prompt (deve ficar no topo do .zshrc)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi'

if ! grep -q "p10k-instant-prompt" "$ZSHRC" 2>/dev/null; then
    # Prepend ao topo do arquivo
    echo "$P10K_INSTANT" | cat - "$ZSHRC" > /tmp/.zshrc_tmp && mv /tmp/.zshrc_tmp "$ZSHRC"
    info "Instant prompt do p10k adicionado ao topo do .zshrc"
fi

{
    if [ -f "$(dirname "$0")/zshrc-additions.zsh" ]; then
        echo "" >> "$ZSHRC"
        cat "$(dirname "$0")/zshrc-additions.zsh" >> "$ZSHRC"
        info "Configurações adicionadas ao .zshrc"
    else
        warn "zshrc-additions.zsh não encontrado. Adicione manualmente ao seu .zshrc"
    fi
}

echo ""
echo "============================================="
echo -e "${GREEN} Instalação concluída!${NC}"
echo "============================================="
echo ""
echo "Próximos passos:"
echo "  1. Configure a fonte do terminal: MesloLGS NF"
echo "     (Terminal → Preferences → Profiles → Font → MesloLGS NF)"
echo "     (iTerm2 → Settings → Profiles → Text → Font → MesloLGS NF)"
echo "  2. Feche e reabra o terminal — o wizard do p10k vai iniciar"
echo "  3. O atuin vai pedir pra criar conta (opcional, pode usar local)"
echo "  4. Pra reconfigurar o p10k depois: p10k configure"
echo ""
echo "Comandos novos disponíveis:"
echo "  ls  → eza com ícones e status Git"
echo "  ll  → listagem detalhada"
echo "  cat → bat com syntax highlighting"
echo "  z   → zoxide (cd inteligente)"
echo "  Ctrl+R → busca fuzzy no histórico (atuin)"
echo ""
