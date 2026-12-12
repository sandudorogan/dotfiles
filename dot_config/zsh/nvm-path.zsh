export NVM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvm"

() {
  emulate -L zsh
  [[ -r "$NVM_DIR/alias/default" ]] || return 0
  local default_alias=$(<"$NVM_DIR/alias/default")
  local node_exe
  case "$default_alias" in
    stable|node)
      if [[ ! -e "$NVM_DIR/alias/$default_alias" && ! -e "$NVM_DIR/alias/stable" ]]; then
        local -a installed
        installed=("$NVM_DIR"/versions/node/v<1->.<->.<->/bin/node(N*n[-1]))
        node_exe=$installed[1]
      fi
      ;;
    v<1->.<->.<->)
      node_exe="$NVM_DIR/versions/node/$default_alias/bin/node"
      ;;
  esac

  # Let NVM resolve aliases that require its version matching.
  if [[ ! -x "$node_exe" ]]; then
    [[ -s "$NVM_DIR/nvm.sh" ]] || return 0
    node_exe=$(source "$NVM_DIR/nvm.sh" --no-use && nvm which --silent default) || return 0
  fi

  path=("${(@)path:#($NVM_DIR/versions/(node|io.js)/*/bin|$NVM_DIR/v<->.<->.<->/bin)}")
  if [[ "$node_exe" == "$NVM_DIR/"* ]]; then
    path=("${node_exe:h}" "${path[@]}")
    export NVM_BIN="${node_exe:h}" NVM_INC="${node_exe:h:h}/include/node"
  else
    unset NVM_BIN NVM_INC
  fi
}
