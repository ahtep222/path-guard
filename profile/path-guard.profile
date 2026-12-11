# Source this from ~/.profile after installing path-guard.
if [ -x "$HOME/.local/bin/path-guard" ]; then
  PATH="$("$HOME/.local/bin/path-guard" --report path --path "$PATH")"
  export PATH
fi
