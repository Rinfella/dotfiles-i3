# XDG Base Directories
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# Define ZDOTDIR to keep $HOME clean
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# Zsh history options
setopt HIST_FIND_NO_DUPS
setopt HIST_EXPIRE_DUPS_FIRST

# Global Env Vars
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8
export LANGUAGE=en_US.UTF-8
export TERMINAL="xterm-kitty"

# ripgrep — point to XDG config file
export RIPGREP_CONFIG_PATH="$XDG_CONFIG_HOME/ripgrep/ripgrep"

# fzf — use fd as backend (respects .gitignore, shows hidden, fast)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# Android SDK
export ANDROID_HOME=/opt/android-sdk

# GUI Settings
export GTK2_RC_FILES="$XDG_CONFIG_HOME/gtk-2.0/gtkrc"

# Mise shims (highest priority for CLI tools & runtimes)
export PATH="$HOME/.local/share/mise/shims:$PATH"

# npm global prefix bin (npmrc sets prefix=$XDG_DATA_HOME/npm). Without this,
# globally installed npm CLIs are shadowed by stale copies in node installs.
export PATH="$HOME/.local/share/npm/bin:$PATH"

# Composer global
export PATH="$HOME/bin:$HOME/.config/composer/vendor/bin:$PATH"

# Yerd PHP shims (php, composer, etc.)
export PATH="$HOME/.local/share/yerd/bin:$PATH"
export PHPRC="$HOME/.local/share/yerd/php-cli.ini"

# late.sh 
export PATH="$HOME/.local/bin:$PATH"

# Android SDK tools
export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin"

# Ansible shared folder
export ANSIBLE_HOME="$XDG_CONFIG_HOME/ansible"

# Atuin & LazySSH
export ATUIN_LOG="error"
export ATUIN_CONFIG_DIR="$XDG_CONFIG_HOME/atuin"
export ATUIN_DATA_DIR="$XDG_DATA_HOME/atuin"
export LAZYSSH_DATA_DIR="$XDG_DATA_HOME/lazyssh"

# AWS CLI 
export AWS_CONFIG_FILE="$XDG_CONFIG_HOME/aws/config"
export AWS_SHARED_CREDENTIALS_FILE="$XDG_CONFIG_HOME/aws/credentials"

# Containers
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export LOCALSTACK_VOLUME_DIR="$XDG_DATA_HOME/localstack"

# Rust & Go 
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export GOPATH="$XDG_DATA_HOME/go"
export PATH="$GOPATH/bin:$PATH"

# NPM & NVM
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npmrc"
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME/npm"
export NVM_DIR="$XDG_DATA_HOME/nvm"
export BUN_INSTALL="$XDG_DATA_HOME/bun"

# Java and Android
export GRADLE_USER_HOME="$XDG_DATA_HOME/gradle"
export ANDROID_USER_HOME="$XDG_DATA_HOME/android"
export _JAVA_OPTIONS="-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"

# SQL History Files
export PSQL_HISTFILE="$XDG_DATA_HOME/psql_history"
export MYSQL_HISTFILE="$XDG_DATA_HOME/mysql_history"
export MARIADB_HISTFILE="$XDG_DATA_HOME/mariadb_history"

# Parallel
export PARALLEL_TMPDIR="$XDG_CACHE_HOME/parallel"

# Ddev
export DDEV_CONFIG_DIR="$XDG_CONFIG_HOME/ddev"

# Yarn
export YARN_CACHE_FOLDER="$XDG_CACHE_HOME/yarn"

# Wget & Curl Configs
export WGETRC="$XDG_CONFIG_HOME/wgetrc"
export CURL_HOME="$XDG_CONFIG_HOME"

# Readline Config
export INPUTRC="$XDG_CONFIG_HOME/inputrc"

# Cleaner Home Directory (Evictions)
export NODE_REPL_HISTORY="$XDG_DATA_HOME/node_repl_history"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export PYTHON_HISTORY="$XDG_STATE_HOME/python_history"
export PULSE_COOKIE="$XDG_CONFIG_HOME/pulse/cookie"

# Shared AI environment variables — auto-export so MCP servers inherit API keys
if [[ -r "$XDG_CONFIG_HOME/ai/env" ]]; then
  set -a
  source "$XDG_CONFIG_HOME/ai/env"
  set +a
fi

# OpenCode — point directly to real doti3 path so file watcher works without symlink ENOTDIR
export OPENCODE_CONFIG_DIR="$HOME/.config/doti3/opencode"

# Gitlab CLI config
export GITLAB_GROUP="lailen"
