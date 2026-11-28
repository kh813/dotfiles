#!/bin/sh
# link-dotfiles.sh : dotfiles のシンボリックリンクを作成
# Usage: ./link-dotfiles.sh [-f|--force] [-h|--help]

DOTFILES_DIR="${HOME}/dotfiles"
FORCE=0
MAX_BACKUPS=8

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Options:
  -f, --force   既存ファイル/ディレクトリをバックアップ（.bk, .bk2..bk${MAX_BACKUPS}）してリンク作成
  -h, --help    このヘルプを表示
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -f|--force)
      FORCE=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

# 既存ファイル/ディレクトリを最大 MAX_BACKUPS 世代までローテーション退避（.bk が最新）
backup_item() {
  _b_dst="$1"

  # 最古世代が既存なら削除（ディレクトリの場合の mv 入れ子防止）
  if [ -e "${_b_dst}.bk${MAX_BACKUPS}" ] || [ -L "${_b_dst}.bk${MAX_BACKUPS}" ]; then
    rm -rf "${_b_dst}.bk${MAX_BACKUPS}"
  fi

  # .bk7 -> .bk8 ... .bk2 -> .bk3
  _b_i=$((MAX_BACKUPS - 1))
  while [ "$_b_i" -ge 2 ]; do
    _b_prev="${_b_dst}.bk${_b_i}"
    _b_next="${_b_dst}.bk$((_b_i + 1))"
    if [ -e "$_b_prev" ] || [ -L "$_b_prev" ]; then
      mv "$_b_prev" "$_b_next"
    fi
    _b_i=$((_b_i - 1))
  done

  # .bk -> .bk2
  if [ -e "${_b_dst}.bk" ] || [ -L "${_b_dst}.bk" ]; then
    mv "${_b_dst}.bk" "${_b_dst}.bk2"
  fi

  # 対象を .bk へ退避
  mv "$_b_dst" "${_b_dst}.bk"
}

# シンボリックリンク作成（link_item <src> <dst>）
link_item() {
  _src="$1"
  _dst="$2"
  _name="$(basename "$_dst")"

  if [ ! -e "$_src" ]; then
    echo "[=] ${_src} not found"
    return
  fi

  # すでに同じリンク先なら何もしない（--force 時も元の .bk を保護）
  if [ -L "$_dst" ] && [ "$(readlink "$_dst")" = "$_src" ]; then
    echo "[=] ${_name} already linked"
    return
  fi

  if [ -e "$_dst" ] || [ -L "$_dst" ]; then
    if [ "$FORCE" -eq 1 ]; then
      backup_item "$_dst"
      ln -s "$_src" "$_dst"
      echo "[+] ${_name} linked (backup: ${_name}.bk)"
    else
      echo "[=] ${_name} exists"
    fi
  else
    ln -s "$_src" "$_dst"
    echo "[+] ${_name} linked"
  fi
}

# shell
link_item "${DOTFILES_DIR}/.commonrc"     "${HOME}/.commonrc"
link_item "${DOTFILES_DIR}/.bashrc"       "${HOME}/.bashrc"
link_item "${DOTFILES_DIR}/.profile"      "${HOME}/.profile"
link_item "${DOTFILES_DIR}/.bash_profile" "${HOME}/.bash_profile"

# zsh
link_item "${DOTFILES_DIR}/.profile"      "${HOME}/.zprofile"
link_item "${DOTFILES_DIR}/.zshrc"        "${HOME}/.zshrc"

# alias
link_item "${DOTFILES_DIR}/.aliasrc"      "${HOME}/.aliasrc"

# vim
link_item "${DOTFILES_DIR}/.vimrc"        "${HOME}/.vimrc"
link_item "${DOTFILES_DIR}/.vim"          "${HOME}/.vim"

# tmux
link_item "${DOTFILES_DIR}/.tmux.conf"    "${HOME}/.tmux.conf"

## etc
#link_item "${DOTFILES_DIR}/.wgetrc"      "${HOME}/.wgetrc"
