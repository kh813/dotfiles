# .bash_profile : 2026/11/28

# .profileを読み込む（.profile内でbashの場合は.bashrcも読み込まれる）
if [ -f "${HOME}/.profile" ]; then
  . "${HOME}/.profile"
elif [ -f "${HOME}/.bashrc" ]; then
  . "${HOME}/.bashrc"
fi
