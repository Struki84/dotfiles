### Navigation shortcuts
alias ls="eza -l --icons --group-directories-first"
alias lst="eza -TL 2 --icons --group-directories-first"
alias lsa="eza -al --icons --group-directories-first"
alias lsd="eza -D"

# Folder shortcuts: "pro" goes to the folder, "pro ASAI/Sou<TAB>" goes further in.
typeset -gA folder_shortcuts=(
  eng   ~/Engineering
  pro   ~/Engineering/Projects
  libs  ~/Engineering/Libraries
  sb    ~/Engineering/Sandbox
  web   ~/Engineering/WebSites
  asai  ~/Engineering/Projects/ASAI/SourceCode
  clipt ~/Engineering/Libraries/clipt
  dot   ~/.dotfiles
)

unalias ${(k)folder_shortcuts} 2>/dev/null
function ${(k)folder_shortcuts}() { cd "${folder_shortcuts[$0]}/$1" }
function _folder_shortcut() { _path_files -/ -W "${folder_shortcuts[$service]}" }
compdef _folder_shortcut ${(k)folder_shortcuts}

alias lg="lazygit"

export SUDO_EDITOR="nvim"
alias "sudoedit"='function _sudoedit(){sudo -e "$1";};_sudoedit'

if command -v pyenv 1>/dev/null 2>&1; then
  python() {
    if [[ -n "${VIRTUAL_ENV}" ]]; then
      "${VIRTUAL_ENV}/bin/python" "$@"
    else
      command python3 "$@"
    fi
  }
fi

# Auto-activate pyenv version + venv when entering a project
function cd() {
  builtin cd "$@"

  if [ -f .python-version ] && command -v pyenv >/dev/null; then
    pyenv local $(cat .python-version)
  fi

  if [ -d ".venv" ]; then
    source .venv/bin/activate 2>/dev/null || true
  elif [ -n "$VIRTUAL_ENV" ]; then
    # Deactivate only once we've left the venv's project tree.
    # (case-glob does a real prefix match; the old `[ ... != ...* ]` did not.)
    local proj="$(dirname "$VIRTUAL_ENV")"
    case "$PWD/" in
      "$proj"/*) ;;  # still inside project -> keep venv active
      *) deactivate 2>/dev/null || true ;;
    esac
  fi
}
