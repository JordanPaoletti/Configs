# edit: open stdin (or an empty buffer) in $EDITOR and print the result to stdout.
#   echo draft | edit | pbcopy
#   edit > notes.txt
# Quit with a non-zero status (:cq in nvim) to abort and output nothing.
function edit() {
  local tmp
  tmp=$(mktemp "${TMPDIR:-/tmp}/edit.XXXXXX") || return 1

  # Capture stdin only when it is piped/redirected
  [[ -t 0 ]] || cat > "$tmp"

  # The editor talks to the terminal so our stdin/stdout can stay pipes
  ${EDITOR:-nvim} "$tmp" </dev/tty >/dev/tty || { rm -f "$tmp"; return 1; }

  cat "$tmp"
  rm -f "$tmp"
}
