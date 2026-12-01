# shellcheck shell=bash
# Jump to the last window you were on, across all tmux sessions.
# `init` installs hooks that record the current and previous window as "session_id:window_id".

if [ "${1:-}" = "init" ]; then
  changed='#{!=:#{session_id}:#{window_id},#{@win_cur}}'
  record='set -gF @win_last "#{@win_cur}" ; set -gF @win_cur "#{session_id}:#{window_id}"'
  # session_attached skips window changes in sessions no client is viewing.
  tmux set-hook -g 'session-window-changed[90]' "if -F \"#{&&:#{session_attached},$changed}\" { $record }"
  tmux set-hook -g 'client-session-changed[90]' "if -F \"$changed\" { $record }"
  exit 0
fi

last=$(tmux show-options -gqv @win_last)
if [ -n "$last" ] && tmux switch-client -t "$last" 2>/dev/null; then
  exit 0
fi
# Nothing recorded yet, or that window was killed.
tmux switch-client -l 2>/dev/null || tmux display-message "no last window"
