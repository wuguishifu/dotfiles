#!/bin/sh

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ln -sfn "$SCRIPT_DIR/.cext" "$HOME/.cext"
. "$SCRIPT_DIR/scripts/edit-region.sh"

# MARK: zshrc
ZSHRC="$HOME/.zshrc"
touch "$ZSHRC"

update_managed_region "$ZSHRC" "#" <<EOF
. "$HOME/.cext/.zsh-ext"
EOF

# MARK: vim
if [ ! -d "$HOME/.vim" ]; then
  mkdir "$HOME/.vim"
fi
ln -sfn "$SCRIPT_DIR/.vim" "$HOME/.vim/settings"
if [ ! -f "$HOME/.vim/autoload/plug.vim" ]; then
  curl \
    -fLo \
    "$HOME/.vim/autoload/plug.vim" \
   --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
fi

VIMRC="$HOME/.vimrc"
touch "$VIMRC"
update_managed_region "$VIMRC" "\"" <<EOF
source $HOME/.cext/.vim-ext
EOF

vim +PlugUpdate +qall

# MARK: screen
ln -sfn "$SCRIPT_DIR/.screenrc" "$HOME/.screenrc"

# MARK: ssh
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
if [ -d "$HOME/.ssh/keys" ] && [ ! -L "$HOME/.ssh/keys" ]; then
  echo "warning: $HOME/.ssh/keys is a real directory, not linking public keys" >&2
else
  ln -sfn "$SCRIPT_DIR/.ssh/keys" "$HOME/.ssh/keys"
fi
# ssh refuses to read group/world-writable config files
chmod go-w "$SCRIPT_DIR/.ssh/config"

SSH_CONFIG="$HOME/.ssh/config"
touch "$SSH_CONFIG"
# `Match all` closes any preceding Host block, which would otherwise scope the Include
update_managed_region "$SSH_CONFIG" "#" <<EOF
Match all
  Include "$SCRIPT_DIR/.ssh/config"
EOF

# MARK: git
git config --global core.excludesFile "$HOME/.cext/.gitignore-ext"

# MARK: agents
mkdir -p "$HOME/.claude"
ln -sfn "$SCRIPT_DIR/AGENTS.md" "$HOME/.claude/CLAUDE.md"
mkdir -p "$HOME/.codex"
ln -sfn "$SCRIPT_DIR/AGENTS.md" "$HOME/.codex/AGENTS.md"

# MARK: agent scripts
mkdir -p "$HOME/.agents/scripts"
ln -sfn "$SCRIPT_DIR/scripts/gpg-status.bash" "$HOME/.agents/scripts/gpg-status.bash"
