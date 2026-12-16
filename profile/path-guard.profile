# Add to ~/.profile after installing the script at ~/.local/bin/path-guard.
# The command returns the cleaned PATH and exits non-zero only with strict mode.
if [ -x "$HOME/.local/bin/path-guard" ]; then
  _pg_clean_path="$("$HOME/.local/bin/path-guard" --report path --path "$PATH" 2>/dev/null || printf '%s' "$PATH")"
  PATH="$_pg_clean_path"
  export PATH
  unset _pg_clean_path
fi
