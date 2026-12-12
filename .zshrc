# =======================================
# Применяйте после сохранения:
#   mkdir -p ~/.zsh ~/.cache
#   rumdl completions zsh > ~/.zsh/_rumdl
#   kubectl completion zsh > ~/.zsh/_kubectl
#   volta completions zsh > ~/.zsh/_volta
#   bw completion --shell zsh > ~/.zsh/_bitwarden
#   glow completion zsh > ~/.zsh/_glow
#   bat --completion zsh > ~/.zsh/_bat
#   eza --completions zsh > ~/.zsh/_eza
# =======================================
#         DEBUGGING & PROFILING
# =======================================
[[ -n "$ZSH_DEBUGRC" ]] && zmodload zsh/zprof

# =======================================
#     КЕШИРОВАНИЕ BREW И НАСТРОЙКА PATH
# =======================================
if [[ ! -f "$HOME/.cache/brew-shellenv.zsh" ]]; then
  mkdir -p "$HOME/.cache"
  /opt/homebrew/bin/brew shellenv > "$HOME/.cache/brew-shellenv.zsh" 2> /dev/null \
    || /usr/local/bin/brew shellenv > "$HOME/.cache/brew-shellenv.zsh" 2> /dev/null
fi
[[ -f "$HOME/.cache/brew-shellenv.zsh" ]] && source "$HOME/.cache/brew-shellenv.zsh"

# Уникальные записи в PATH (защита от дублей при source ~/.zshrc)
typeset -U path PATH
export VOLTA_HOME="$HOME/.volta"
export BUN_INSTALL="$HOME/.bun"

path=(
  "$HOME/.local/bin"
  "$VOLTA_HOME/bin"
  "$BUN_INSTALL/bin"
  "/usr/local/opt/curl/bin"
  $path
)
export PATH

# =======================================
#          ZSH-DEFER (ленивый загрузчик)
# =======================================
if [[ -f ~/zsh-defer/zsh-defer.plugin.zsh ]]; then
  source ~/zsh-defer/zsh-defer.plugin.zsh
else
  function zsh-defer() { "$@"; }
fi

# =======================================
#          ТЕМА: STARSHIP
# =======================================
if command -v starship &> /dev/null; then
  eval "$(starship init zsh)"
else
  PROMPT='%F{green}%n@%m %F{blue}%~%f %# '
fi

# =======================================
#       ЯЗЫК, РЕДАКТОР, ПЕЙДЖЕРЫ И ЛИМИТЫ
# =======================================
export LANG=en_US.UTF-8
export EDITOR="${SSH_CONNECTION:+vim}"
export EDITOR="${EDITOR:-nvim}"
export SSH_KEY_PATH="$HOME/.ssh/rsa_id"

if command -v moor &> /dev/null; then
  export PAGER="moor"
  export MOOR="--no-linenumbers"
fi

if command -v bat &> /dev/null; then
  export BAT_THEME="ansi"
  export BAT_PAGER="less -RF"
  export DELTA_PAGER="less -RF"
  export MANPAGER="sh -c 'col -bx | bat -l man -p --paging=always --pager=\"less -RF\"'"
  export MANROFFOPT="-c"
  export BAT_STYLE="numbers,changes,header"
fi

ulimit -n 65536

# =======================================
#          ИСТОРИЯ КОМАНД
# =======================================
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt EXTENDED_HISTORY       # Записывать время выполнения команды
setopt SHARE_HISTORY          # Общая история между открытыми вкладками
setopt HIST_EXPIRE_DUPS_FIRST # Удалять дубли первыми при переполнении
setopt HIST_IGNORE_DUPS       # Не записывать подряд идущие дубли
setopt HIST_IGNORE_ALL_DUPS   # Удалять старый дубль, если команда повторилась
setopt HIST_IGNORE_SPACE      # Не сохранять команды, начинающиеся с пробела
setopt HIST_REDUCE_BLANKS     # Убирать лишние пробелы
setopt HIST_VERIFY            # Не выполнять сразу после подстановки из истории (!!, !$)

# =======================================
#      НАВИГАЦИЯ И НАТИВНЫЕ ОПЦИИ ZSH
# =======================================
setopt AUTO_CD              # Переход в папку просто по вводу её имени
setopt AUTO_PUSHD           # Запоминать историю переходов (cd -)
setopt PUSHD_IGNORE_DUPS    # Не дублировать папки в стеке
setopt INTERACTIVE_COMMENTS # Разрешить комментарии # в интерактивном вводе
setopt CORRECT              # Предлагать исправление опечаток в именах команд
setopt EXTENDED_GLOB        # Расширенный поиск по шаблонам (**, ~, квалификаторы)
setopt NO_CLOBBER           # Защита от случайной перезаписи файла через > (используй >|)

# =======================================
#          БИДИНГИ КЛАВИШ
# =======================================
bindkey -e

# Редактирование текущей командной строки в $EDITOR (nvim) по Ctrl+X Ctrl+E
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# Поиск по истории введённого префикса стрелками Вверх/Вниз
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Прыжки по словам (Option+Left/Right и Ctrl+Left/Right) и Delete
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[3~' delete-char
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# =======================================
#          КОМПЛЕШЕНЫ (один быстрый вызов)
# =======================================
export ZSH_COMPDUMP="$HOME/.zcompdump"
fpath=("$HOME/.zsh/oc" "$HOME/.zsh/pure" "$HOME/.zsh" $fpath)

zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion::complete:*' gain-privileges true

compaudit() { :; }

autoload -Uz compinit
local _compdump_expired=($ZSH_COMPDUMP(#qN.mh+24))

# Пересобираем кеш только если файла нет или он старше 24 часов
if [[ ! -f "$ZSH_COMPDUMP" || ${#_compdump_expired} -gt 0 ]]; then
  compinit -d "$ZSH_COMPDUMP"
else
  compinit -C -d "$ZSH_COMPDUMP"
fi

# =======================================
#          FZF НАСТРОЙКИ (с eza и bat)
# =======================================
export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
export FZF_DEFAULT_OPTS="--height 100% --border --color=bg:-1,gutter:-1,preview-bg:-1,fg:-1,fg+:7:bold,bg+:0,hl:3,hl+:3,info:6,prompt:5,pointer:5,marker:1,spinner:3,header:4"
export FZF_COMPLETION_PATH_OPTS='--walker file,dir,follow,hidden'
export FZF_COMPLETION_DIR_OPTS='--walker dir,follow,hidden'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

export FZF_CTRL_T_OPTS="
  --preview '([[ -f {} ]] && (bat --style=numbers,changes --color=always {} || cat {})) || ([[ -d {} ]] && (eza --tree --level=2 --color=always --icons {} 2>/dev/null || ls -la {}) | head -200) || echo {}'
  --preview-window right:60%:wrap
"

export FZF_ALT_C_OPTS="
  --preview '(eza --tree --level=2 --color=always --icons {} 2>/dev/null || ls -la {}) | head -200'
  --preview-window right:50%:wrap
"

export FZF_CTRL_R_OPTS="
  --preview 'echo {} | sed -E \"s/^[[:space:]]*[0-9]+[[:space:]]*//\" | bat --language=sh --style=plain --color=always 2>/dev/null || echo {}'
  --preview-window down:4:hidden:wrap
  --bind '?:toggle-preview'
  --bind 'ctrl-y:execute-silent(echo -n {} | sed -E \"s/^[[:space:]]*[0-9]+[[:space:]]*//\" | pbcopy)+abort'
  --color header:italic
  --header 'Ctrl-Y: скопировать в буфер | ?: показать/скрыть превью'
"

# =======================================
#      ЛЕНИВЫЕ ЗАГРУЗКИ (через zsh-defer)
# =======================================
if command -v fzf &> /dev/null; then
  zsh-defer -c 'source <(fzf --zsh)'
elif [[ -f ~/.fzf.zsh ]]; then
  zsh-defer source ~/.fzf.zsh
fi

[[ -f "$HOME/.jfrog/jfrog_zsh_completion" ]] && zsh-defer source "$HOME/.jfrog/jfrog_zsh_completion"
[[ -f "$HOME/.iterm2_shell_integration.zsh" ]] && zsh-defer source "$HOME/.iterm2_shell_integration.zsh"
zsh-defer -c 'autoload -Uz zmv'

if command -v vault &> /dev/null; then
  zsh-defer -c '
    autoload -U +X bashcompinit && bashcompinit
    complete -o nospace -C "$(command -v vault)" vault
  '
fi

command -v am &> /dev/null && zsh-defer -c 'eval "$(am init zsh)"'
command -v typo &> /dev/null && zsh-defer -c 'eval "$(typo init zsh)"'

# ВАЖНО: zsh-syntax-highlighting идёт ПОСЛЕДНИМ из плагинов, меняющих ZLE
[[ -f "$HOME/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] \
  && zsh-defer source "$HOME/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# =======================================
#          ПРОКСИ
# =======================================
alias proxy='export http_proxy="http://a.makeev%40mts.ai:${MTSAI_PASSWORD}@proxy-eurotunnel.mts.ai:3128"; export https_proxy=$http_proxy; export all_proxy=$http_proxy'
alias disproxy='unset http_proxy https_proxy all_proxy'

export NO_PROXY="github.com,ghcr.io,*.ghcr.io,*.github.com,*.githubusercontent.com"
export no_proxy="$NO_PROXY"

# =======================================
#   ЛЕНИВАЯ КОМПИЛЯЦИЯ КОНФИГА (.zwc)
# =======================================
zsh-defer -c '
  if [[ ! -f "$HOME/.zshrc.zwc" || "$HOME/.zshrc" -nt "$HOME/.zshrc.zwc" ]]; then
    zcompile "$HOME/.zshrc"
  fi
  if [[ -f "$ZSH_COMPDUMP" && ( ! -f "${ZSH_COMPDUMP}.zwc" || "$ZSH_COMPDUMP" -nt "${ZSH_COMPDUMP}.zwc" ) ]]; then
    zcompile "$ZSH_COMPDUMP"
  fi
'

# =======================================
#          DEBUGGING REPORT
# =======================================
[[ -n "$ZSH_DEBUGRC" ]] && zprof
