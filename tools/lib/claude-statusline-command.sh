#!/usr/bin/env bash
# Claude Code status line script
# Reads JSON from stdin and prints a formatted status line.

input=$(cat)

# --- model + reasoning effort ---
model=$(echo "$input" | jq -r '.model.display_name // empty')
# effort.level: low|medium|high|xhigh|max. Absent when the model has no effort parameter.
effort=$(echo "$input" | jq -r '.effort.level // empty')
# Only call out thinking when it is explicitly off (5.x models always think).
thinking_off=$(echo "$input" | jq -r 'if .thinking.enabled == false then "1" else empty end')
model_str="$model"
[ -n "$effort" ] && model_str="$model_str ($effort)"
[ -n "$thinking_off" ] && model_str="$model_str no-think"

# --- cwd ---
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
# Abbreviate home directory
cwd="${cwd/#$HOME/~}"

# --- git repo (owner/name) ---
repo=$(echo "$input" | jq -r '.workspace.repo | if . then .owner + "/" + .name else empty end')

# --- git branch (read from filesystem, skipping optional locks) ---
branch=""
in_git_repo=false
if [ -n "$cwd" ]; then
  # Resolve ~ back to $HOME for git
  real_cwd="${cwd/#\~/$HOME}"
  branch=$(git -C "$real_cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
  if git -C "$real_cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    in_git_repo=true
  fi
fi

# --- logged-in account (team / organization) ---
# Not in the stdin JSON; read from Claude Code's own config file instead.
# CLAUDE_CONFIG_DIR relocates that file when set.
claude_cfg="${CLAUDE_CONFIG_DIR:-$HOME}/.claude.json"
org=""
if [ -r "$claude_cfg" ]; then
  org=$(jq -r '.oauthAccount.organizationName // empty' "$claude_cfg" 2>/dev/null)
fi

# --- context window ---
# used_percentage is pre-calculated. total_input + total_output = tokens currently in the window.
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
ctx_tokens=$(echo "$input" | jq -r '
  .context_window
  | if (.total_input_tokens // .total_output_tokens) == null then empty
    else ((.total_input_tokens // 0) + (.total_output_tokens // 0)) end')
ctx_str=""
if [ -n "$used_pct" ]; then
  ctx_str=$(printf "ctx:%.0f%%" "$used_pct")
  if [ -n "$ctx_tokens" ]; then
    # Format as thousands with one decimal, e.g. 69.4k or 0.7k
    tok_str=$(awk -v t="$ctx_tokens" 'BEGIN { printf "%.1fk", t / 1000 }')
    ctx_str="$ctx_str $tok_str"
  fi
fi

# --- Claude.ai rate limits ---
# used_percentage: 0-100. resets_at: unix epoch seconds when the window rolls over.
now=$(date +%s)
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
week_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
week_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

# Time until a reset, as a one-decimal count of the given unit (3600 = hours, 86400 = days).
time_until() {
  local reset_at="$1" unit_secs="$2"
  awk -v r="$reset_at" -v n="$now" -v u="$unit_secs" 'BEGIN { d = r - n; if (d < 0) d = 0; printf "%.1f", d / u }'
}

five_str=""
if [ -n "$five_pct" ]; then
  five_str=$(printf "5h:%.0f%%" "$five_pct")
  [ -n "$five_reset" ] && five_str="$five_str Re:$(time_until "$five_reset" 3600)h"
fi
week_str=""
if [ -n "$week_pct" ]; then
  week_str=$(printf "7d:%.0f%%" "$week_pct")
  [ -n "$week_reset" ] && week_str="$week_str Re:$(time_until "$week_reset" 86400)d"
fi

# --- prompt cache ---
# prompt_cache appears after the first API response. expires_at (epoch secs) is when
# the cached prefix goes cold; Claude Code re-runs this script at that moment.
# (Not `// empty`: jq's // treats false as missing, which would hide "cold".)
cache_warm=$(echo "$input" | jq -r '.prompt_cache.warm | if . == null then empty else tostring end')
cache_exp=$(echo "$input" | jq -r '.prompt_cache.expires_at // empty')
cache_exp="${cache_exp%.*}"
cache_str=""
if [ -n "$cache_warm" ]; then
  if [ "$cache_warm" = true ] && [ -n "$cache_exp" ] && [ "$cache_exp" -gt "$now" ]; then
    cache_str="cache:warm $(( (cache_exp - now + 59) / 60 ))m"
  elif [ "$cache_warm" = true ] && [ -z "$cache_exp" ]; then
    cache_str="cache:warm"
  else
    cache_str="cache:cold"
  fi
fi

# --- assemble parts ---
# Location group: cwd, repo, branch
location_parts=()
[ -n "$cwd" ] && location_parts+=("$cwd")
[ -n "$repo" ] && location_parts+=("($repo)")
[ -n "$branch" ] && location_parts+=("[🌲 $branch]")

# Session group: model, context, usage
session_parts=()
[ -n "$model_str" ] && session_parts+=("$model_str")
[ -n "$ctx_str" ] && session_parts+=("$ctx_str")
[ -n "$cache_str" ] && session_parts+=("$cache_str")
[ -n "$five_str" ] && session_parts+=("$five_str")
[ -n "$week_str" ] && session_parts+=("$week_str")
[ -n "$org" ] && session_parts+=("$org")

# Join an array with " | "
join_parts() {
  local joined=""
  local part
  for part in "$@"; do
    if [ -z "$joined" ]; then
      joined="$part"
    else
      joined="$joined | $part"
    fi
  done
  printf "%s" "$joined"
}

if [ "$in_git_repo" = true ]; then
  # In a git repo: location on line 1, session on its own line
  printf "%s\n%s" "$(join_parts "${location_parts[@]}")" "$(join_parts "${session_parts[@]}")"
else
  # Not in a git repo: everything on one line
  join_parts "${location_parts[@]}" "${session_parts[@]}"
fi
