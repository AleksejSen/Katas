#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

T() { runuser -u student -- env HOME=/home/student tmux "$@" 2>/dev/null; }

# B1: session "work" with windows "editor" and "logs"
windows=$(T list-windows -t =work -F '#W')
grep -qx editor <<< "$windows" && grep -qx logs <<< "$windows" \
    && pass "B1 session work has windows editor and logs" \
    || fail "B1 session work has windows editor and logs"

# B2: work:logs split in two, one pane following app.log
panes=$(T list-panes -t =work:logs -F '#{pane_current_command}')
[[ $(grep -c . <<< "$panes") == 2 ]] \
    && pass "B2 window logs has 2 panes" \
    || fail "B2 window logs has 2 panes"
grep -qx tail <<< "$panes" \
    && pass "B2 one pane runs tail -f" \
    || fail "B2 one pane runs tail -f app.log"

# B3: backup.sh ran to the end inside session "job"
if [[ $(cat "$P/backup.done" 2>/dev/null) == "backup finished in tmux session: job" ]]; then
    pass "B3 backup finished inside session job"
else
    fail "B3 backup finished inside session job  (~/practice/e16/backup.done)"
fi

# B4: the ticket number from the incident scrollback
check_output ticket "INC-$(cat "$STATE/ticket")" "B4 ticket found in the scrollback"

# B5: old-debug is gone
T has-session -t =old-debug && fail "B5 session old-debug killed" || pass "B5 session old-debug killed"

# B6: ~/.tmux.conf written and loaded into the running server
conf=/home/student/.tmux.conf
if [[ -f $conf ]] && grep -q prefix "$conf"; then
    pass "B6 ~/.tmux.conf exists"
else
    fail "B6 ~/.tmux.conf exists and sets the prefix"
fi
[[ $(T show-options -gv prefix) == C-a ]]   && pass "B6 prefix is Ctrl+A"   || fail "B6 prefix is Ctrl+A (loaded? tmux source-file ~/.tmux.conf)"
[[ $(T show-options -gv mouse) == on ]]     && pass "B6 mouse is on"        || fail "B6 mouse is on"
[[ $(T show-options -gv base-index) == 1 ]] && pass "B6 windows start at 1" || fail "B6 base-index is 1"
T list-keys -T prefix r | grep -q source-file \
    && pass "B6 prefix r reloads the config" \
    || fail "B6 prefix r reloads the config"

# B7: shuffle:code = shell + tail, less moved to window notes, build gone
code=$(T list-panes -t =shuffle:code -F '#{pane_current_command}')
[[ $(grep -c . <<< "$code") == 2 ]] && grep -qx tail <<< "$code" && ! grep -qx less <<< "$code" \
    && pass "B7 window code has 2 panes: shell and tail" \
    || fail "B7 window code has 2 panes: shell and tail (no less)"
[[ $(T list-panes -t =shuffle:notes -F '#{pane_current_command}') == less ]] \
    && pass "B7 less is in its own window notes" \
    || fail "B7 less is in its own window notes"
T list-windows -t =shuffle -F '#W' | grep -qx build \
    && fail "B7 window build is gone" \
    || pass "B7 window build is gone"
# B8: vi copy mode, splits in the current directory
[[ $(T show-options -gwv mode-keys) == vi ]] && pass "B8 mode-keys vi" || fail "B8 mode-keys vi"
T list-keys -T prefix % | grep -q pane_current_path && T list-keys -T prefix '"' | grep -q pane_current_path \
    && pass "B8 splits open in the current directory" \
    || fail "B8 prefix % and prefix \" split with -c \"#{pane_current_path}\""

# Part C: the key pressed after the prefix. Accept "d", "ctrl+b d", "C-b d", "prefix d"
key() {
    norm < "$1" | head -n1 \
        | sed -E 's/^(prefix|(ctrl|control|c)[-+ ]?[ab])[[:space:]]*(\+|,|then)?[[:space:]]*//I'
}
quiz() {
    local f=$A/$1 label=$2 want=$3
    if [[ ! -f $f ]]; then fail "$label  (missing ~/answers/e16/$1)"; return; fi
    [[ $(key "$f") == "$want" ]] && pass "$label" || fail "$label"
}
quiz q1 "Q1 detach"                  d
quiz q2 "Q2 new window"              c
quiz q3 "Q3 next window"             n
quiz q4 "Q4 split left | right"      %
quiz q5 "Q5 split top / bottom"      '"'
quiz q6 "Q6 copy mode"               '['
quiz q7 "Q7 zoom pane"               z
quiz q8 "Q8 rename window"           ,
check_cmd q9  '^[[:space:]]*tmux +(a|at|attach|attach-session) +-t *=?work[[:space:]]*$' "Q9 attach to work"
check_cmd q10 '^[[:space:]]*tmux +(ls|list-sessions)[[:space:]]*$'                      "Q10 list sessions"
quiz q11 "Q11 pane to its own window" '!'
quiz q12 "Q12 mark pane"              m
check_cmd q13 '^[[:space:]]*tmux +(join-pane|joinp|move-pane|movep)( +-[dhvb]+)*( +-s *=?shuffle:build(\.0)?( +-[dhvb]+)* +-t *=?shuffle:code|( +-[dhvb]+)* +-t *=?shuffle:code( +-[dhvb]+)* +-s *=?shuffle:build(\.0)?)( +-[dhvb]+)*[[:space:]]*$' "Q13 join-pane build into code"
check_cmd q14 '^[[:space:]]*tmux +(new|new-session) +(-A +-s *=?work|-s *=?work +-A|-As *work)[[:space:]]*$' "Q14 attach or create work"

finish
