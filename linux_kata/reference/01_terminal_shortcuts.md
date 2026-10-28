# Terminal Shortcuts Reference

This reference covers essential terminal keyboard shortcuts for efficient command line navigation and editing.

## Table of Contents

1. [Command Line Editing](#command-line-editing)
2. [Navigation Shortcuts](#navigation-shortcuts)
3. [History Shortcuts](#history-shortcuts)
4. [Process Control](#process-control)
5. [Screen and Tmux](#screen-and-tmux)
6. [Terminal Control](#terminal-control)

---

## Command Line Editing

### Basic Editing

```bash
Ctrl+A        # Move to beginning of line
Ctrl+E        # Move to end of line
Ctrl+B        # Move left one character
Ctrl+F        # Move right one character
Alt+B         # Move left one word
Alt+F         # Move right one word
```

### Text Manipulation

```bash
Ctrl+U        # Cut from cursor to beginning of line
Ctrl+K        # Cut from cursor to end of line
Ctrl+W        # Cut from cursor to previous word
Alt+D         # Cut from cursor to next word
Ctrl+Y        # Paste (yank) last cut text
Alt+Y         # Cycle through previous yanks
```

### Deletion

```bash
Ctrl+D        # Delete character under cursor (also exits shell if empty)
Ctrl+H        # Delete character before cursor (same as Backspace)
Ctrl+?        # Delete character before cursor (alternate)
```

### Clear and Reset

```bash
Ctrl+C        # Cancel current command
Ctrl+L        # Clear screen (same as 'clear' command)
Ctrl+G        # Abort current editing
```

---

## Navigation Shortcuts

### History Navigation

```bash
Ctrl+P        # Previous command (same as Up arrow)
Ctrl+N        # Next command (same as Down arrow)
Alt+<         # First command in history
Alt+>         # Last command in history
```

### History Search

```bash
Ctrl+R        # Search backward in command history
Ctrl+S        # Search forward in command history (may need to enable)
```

### Incremental Search

```bash
# Press Ctrl+R then type to search
# Press Ctrl+R again to find next match
# Press Enter to execute found command
# Press Ctrl+G to cancel search
```

---

## History Shortcuts

### History Expansion

```bash
!!           # Execute last command
!$           # Last argument of last command
!*           # All arguments of last command
!n           # Execute nth command in history
!-n          # Execute nth command from end
!string      # Execute most recent command starting with string
!?string     # Execute most recent command containing string
^old^new     # Replace old with new in last command
```

### History Examples

```bash
ls /home/user
!!           # Repeats: ls /home/user

cd /etc
!!           # Repeats: cd /etc

ls /home/user Documents
!$           # Executes: ls Documents

grep "error" log.txt
^error^warning  # Executes: grep "warning" log.txt
```

### History Management

```bash
history       # Show command history
history n     # Show last n commands
!n           # Execute command number n
!-n          # Execute nth command from end
history -c   # Clear history
```

---

## Process Control

### Job Control

```bash
Ctrl+Z        # Suspend current process (send to background)
bg           # Resume suspended job in background
fg           # Bring background job to foreground
jobs         # List background jobs
kill %n      # Kill job number n
```

### Signal Sending

```bash
Ctrl+C        # Send SIGINT (interrupt)
Ctrl+\        # Send SIGQUIT (quit with core dump)
Ctrl+D        # Send EOF (end of input, exits shell if empty)
Ctrl+S        # Pause output to screen (XOFF)
Ctrl+Q        # Resume output to screen (XON)
```

### Background/Foreground

```bash
command &     # Run command in background
Ctrl+Z        # Suspend current process
bg           # Resume in background
fg           # Bring to foreground
fg %1        # Bring job 1 to foreground
```

---

## Screen and Tmux

### Screen Basics

```bash
screen        # Start new screen session
screen -r     # Reattach to screen session
screen -ls    # List screen sessions
Ctrl+A d      # Detach from screen
Ctrl+A c      # Create new window
Ctrl+A n      # Next window
Ctrl+A p      # Previous window
Ctrl+A 0-9    # Switch to window 0-9
Ctrl+A "      # List windows
Ctrl+A k      # Kill current window
```

### Tmux Basics

```bash
tmux          # Start new tmux session
tmux attach   # Attach to last session
tmux ls       # List sessions
tmux attach -t name  # Attach to named session
Ctrl+B d      # Detach from session
Ctrl+B c      # Create new window
Ctrl+B n      # Next window
Ctrl+B p      # Previous window
Ctrl+B 0-9    # Switch to window 0-9
Ctrl+B w      # List windows
Ctrl+B &      # Kill current window
Ctrl+B ,      # Rename window
Ctrl+B %      # Split horizontally
Ctrl+B "      # Split vertically
Ctrl+B o      # Switch to next pane
Ctrl+B x      # Close pane
```

---

## Terminal Control

### Tab Completion

```bash
Tab          # Auto-complete command or filename
Tab Tab      # Show all possible completions
Alt+?         # Show all possible completions
Alt+*         # Insert all possible completions
```

### Case Modification

```bash
Alt+U         # Uppercase from cursor to end of word
Alt+L         # Lowercase from cursor to end of word
Alt+C         # Capitalize word
```

### Transposition

```bash
Ctrl+T        # Swap current character with previous
Alt+T         # Swap current word with previous
```

### Miscellaneous

```bash
Alt+.         # Cycle through last arguments of previous commands
Alt+_         # Same as Alt+.
Ctrl+X Ctrl+E # Edit command line in editor (EDITOR)
Ctrl+X Ctrl+V # Display version information
```

---

## Practical Examples

### Editing Long Commands

```bash
# Long command that needs editing
long_command_here_with_many_parameters

# Edit it:
Ctrl+A        # Go to start
Ctrl+E        # Go to end
Alt+B         # Back one word
Alt+F         # Forward one word
Ctrl+U        # Cut to start
Ctrl+Y        # Paste
```

### History Search

```bash
# Search for previous git command
Ctrl+R
(type: git)
(find your command)
Press Enter to execute
```

### Fixing Typos

```bash
# Typo in last command
gir status

# Fix it:
^gir^git     # Executes: git status
```

### Reusing Arguments

```bash
mkdir /path/to/directory
cd !$        # Executes: cd /path/to/directory
```

### Managing Long Output

```bash
# Pause output
command | less
Ctrl+S        # Pause
Ctrl+Q        # Resume
```

---

## Terminal Emulator Shortcuts

### Common Terminal Emulator Shortcuts

```bash
Ctrl+Shift+C  # Copy (in most terminals)
Ctrl+Shift+V  # Paste (in most terminals)
Ctrl+Shift+N  # New terminal window
Ctrl+Shift+T  # New terminal tab
Ctrl+Shift+W  # Close current tab
Ctrl+Shift+Q  # Close terminal
Ctrl+PgUp     # Previous tab
Ctrl+PgDn     # Next tab
Ctrl+Shift+PgUp  # Move tab left
Ctrl+Shift+PgDn  # Move tab right
```

### Note on Alt Key

Some terminals use Alt key combinations for menu access. If Alt+key doesn't work:
- Try Esc+key instead
- Configure terminal to send Alt key as Meta key
- Use Ctrl+key alternatives when available

---

## Summary of Essential Shortcuts

### Most Used Shortcuts

```bash
Ctrl+A        # Beginning of line
Ctrl+E        # End of line
Ctrl+U        # Cut to beginning
Ctrl+K        # Cut to end
Ctrl+Y        # Paste
Ctrl+L        # Clear screen
Ctrl+C        # Cancel
Ctrl+R        # Search history
Tab          # Autocomplete
!!           # Last command
!$           # Last argument
```

### Learning Path

1. **Start with**: Ctrl+A, Ctrl+E, Ctrl+L, Tab
2. **Add**: Ctrl+U, Ctrl+K, Ctrl+Y
3. **Learn**: Ctrl+R for history search
4. **Master**: Alt+B, Alt+F for word navigation
5. **Advanced**: Screen/tmux for session management

These shortcuts will dramatically improve your command line efficiency!
