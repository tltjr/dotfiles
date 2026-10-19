#!/bin/bash
# Bootstrap script for tmux sessions
# Called automatically by WezTerm on startup to create fresh sessions

# Use full path to tmux since wezterm's os.execute may not have /opt/homebrew/bin in PATH
TMUX="/opt/homebrew/bin/tmux"

PIT_DIR="$HOME/src/bonfire-pit"
MATCHBOOK_DIR="$HOME/src/matchbook"
FIREWOOD_DIR="$HOME/src/firewood-rack"
TEMP_DIR="$HOME/temp"

# Clean up orphaned nvim processes from previous sessions
# These accumulate when tmux sessions are killed but nvim doesn't terminate
cleanup_orphaned_nvim() {
  # Kill ALL nvim processes - they'll be restarted by this bootstrap anyway
  pkill -9 nvim 2>/dev/null || true
  # Kill orphaned copilot language servers
  pkill -9 -f "copilot-language-server" 2>/dev/null || true
  # Small delay to ensure processes are cleaned up before creating new sessions
  sleep 0.5
}

ensure_fresh_session() {
  local session_name=$1

  if $TMUX has-session -t "$session_name" 2>/dev/null; then
    $TMUX kill-session -t "$session_name"
  fi
}

# Clean up orphans before creating new sessions
cleanup_orphaned_nvim

# Ensure temp directory and scratch files exist
mkdir -p "$TEMP_DIR"
touch "$TEMP_DIR/scratch.rb" "$TEMP_DIR/scratch.sql"

# =============================================================================
# Session 1: rails
# 3 windows: psql, rails console, rails server
# =============================================================================
ensure_fresh_session "rails"

$TMUX new-session -d -s rails -c "$PIT_DIR" -n "pgcli"
$TMUX send-keys -t rails:1 "pgcli -d bonfire_pit_dev" Enter

$TMUX new-window -t rails -c "$PIT_DIR" -n "console"
$TMUX send-keys -t rails:2 "rails console" Enter

$TMUX new-window -t rails -c "$PIT_DIR" -n "server"
$TMUX send-keys -t rails:3 "rails server" Enter

# Select first window
$TMUX select-window -t rails:1

# =============================================================================
# Session 2: local
# 4 windows: scratch files, then project editors
# =============================================================================
ensure_fresh_session "local"

# Window 1: scratch files
$TMUX new-session -d -s local -c "$TEMP_DIR" -n "Scratch"
$TMUX set-option -w -t local:1 automatic-rename off
$TMUX send-keys -t local:1 "nvim scratch.sql scratch.rb" Enter

# Window 2: Matchbook
$TMUX new-window -t local -c "$MATCHBOOK_DIR" -n "Matchbook"
$TMUX set-option -w -t local:2 automatic-rename off
$TMUX send-keys -t local:2 "nvim" Enter

# Window 3: Bonfire Pit
$TMUX new-window -t local -c "$PIT_DIR" -n "Bonfire Pit"
$TMUX set-option -w -t local:3 automatic-rename off
$TMUX send-keys -t local:3 "nvim" Enter

# Window 4: Firewood Rack
$TMUX new-window -t local -c "$FIREWOOD_DIR" -n "Firewood Rack"
$TMUX set-option -w -t local:4 automatic-rename off
$TMUX send-keys -t local:4 "nvim" Enter

# Select first window
$TMUX select-window -t local:1

# Reload config to ensure TPM plugins (powerkit) initialize properly
$TMUX source-file ~/.tmux.conf 2>/dev/null || true
