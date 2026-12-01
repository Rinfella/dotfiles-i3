# Tmux auto-start logic
if [[ $- == *i* ]] && [ -z "$TMUX" ] && [ -z "${NO_TMUX:-}" ] && command -v tmux >/dev/null 2>&1; then
  if [ -n "$SSH_CONNECTION" ]; then
    # On SSH session, use host-based session
    exec tmux -u new-session -A -s "ssh-$(hostname)"
  else
    next_session_name() {
      local i=1
      while tmux has-session -t "=session$i" 2>/dev/null; do
        ((i++))
      done
      echo "session$i"
    }

    # Find the most recently active unattached session
    latest_unattached=$(tmux list-sessions -F "#{session_activity} #{session_attached} #{session_name}" 2>/dev/null \
      | sort -r \
      | awk '$2 == "0" {print $3; exit}')

    if [ -n "$latest_unattached" ]; then
      if [ "$latest_unattached" = "0" ]; then
        latest_unattached=$(next_session_name)
        tmux rename-session -t "=0" "$latest_unattached"
      fi
      exec tmux -u attach-session -t "=$latest_unattached"
    else
      exec tmux -u new-session -s "$(next_session_name)"
    fi
  fi
fi
