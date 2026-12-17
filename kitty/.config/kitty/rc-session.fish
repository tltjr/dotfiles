#!/usr/bin/env fish
# Attach to the "rc" tmux session, creating it (with one `claude rc` window
# per project) if it doesn't exist yet.
if tmux has-session -t rc 2>/dev/null
    tmux attach-session -t rc
else
    tmux new-session -d -s rc -n burndown -c ~/src/burndown 'claude rc'
    tmux new-window -t rc -n llm-wiki -c ~/src/llm-wiki 'claude rc'
    tmux new-window -t rc -n pyramid -c ~/src/pyramid 'claude rc'
    tmux select-window -t rc:1
    tmux attach-session -t rc
end
