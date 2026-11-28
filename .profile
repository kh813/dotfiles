# .profile : 2026/11/28
# ログインシェル共通設定 - POSIX sh / bash / zsh (.zprofile) 両対応
# 注意: Linux の /bin/sh (dash 等) からも読み込まれるため、POSIX sh 互換構文のみで記述すること

# ユーザー固有の PATH を追加（重複防止）
if [ -d "$HOME/bin" ]; then
  case ":$PATH:" in
    *":$HOME/bin:"*) ;;
    *) PATH="$HOME/bin:$PATH" ;;
  esac
fi

if [ -d "$HOME/.local/bin" ]; then
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH" ;;
  esac
fi

export PATH

# OSごとのログイン時環境設定
case "$(uname)" in
  "Darwin")
    # Homebrew (Apple Silicon)
    if [ -x "/opt/homebrew/bin/brew" ]; then
      if [ -n "$ZSH_VERSION" ]; then
        eval "$(/opt/homebrew/bin/brew shellenv zsh)"
      elif [ -n "$BASH_VERSION" ]; then
        eval "$(/opt/homebrew/bin/brew shellenv bash)"
      else
        eval "$(/opt/homebrew/bin/brew shellenv sh)"
      fi
    fi
    ;;
esac

# bash のログインシェルは .bashrc を自動で読み込まないため明示的に読み込む
# （zsh のログインシェルは .zprofile の後に自動で .zshrc を読み込むため不要）
if [ -n "$BASH_VERSION" ]; then
  if [ -f "$HOME/.bashrc" ]; then
    . "$HOME/.bashrc"
  fi
fi
