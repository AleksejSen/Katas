# Linux Kata: Terminal Shortcuts

**Topics:** Command line editing, navigation shortcuts, history, process control

---

## Exercise 1: Basic Line Navigation

**Problem:**
1. Type a long command
2. Move to the beginning of the line (Ctrl+A)
3. Move to the end of the line (Ctrl+E)
4. Move left one character (Ctrl+B)
5. Move right one character (Ctrl+F)
6. Clear the screen (Ctrl+L)

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 2: Word Navigation

**Problem:**
1. Type a command with multiple words
2. Move left one word (Alt+B)
3. Move right one word (Alt+F)
4. Navigate between words in your command
5. Edit a word in the middle of the command

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 3: Text Manipulation

**Problem:**
1. Type a command
2. Cut from cursor to beginning (Ctrl+U)
3. Paste it back (Ctrl+Y)
4. Cut from cursor to end (Ctrl+K)
5. Cut previous word (Ctrl+W)
6. Paste all cut text (Ctrl+Y)

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 4: History Navigation

**Problem:**
1. Execute several different commands
2. Go to previous command (Ctrl+P or Up arrow)
3. Go to next command (Ctrl+N or Down arrow)
4. Search command history (Ctrl+R)
5. Find a previous command you used

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 5: History Expansion

**Problem:**
1. Execute a command
2. Re-execute it using !!
3. Execute a command with arguments
4. Reuse the last argument using !$
5. Fix a typo in the last command using ^old^new

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 6: Process Control

**Problem:**
1. Start a long-running command (e.g., sleep 100)
2. Suspend it (Ctrl+Z)
3. Resume it in background (bg)
4. Bring it to foreground (fg)
5. Cancel a command (Ctrl+C)

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 7: Tab Completion

**Problem:**
1. Type a command and press Tab to autocomplete
2. Type a file path and press Tab to autocomplete
3. Press Tab twice to see all possible completions
4. Complete a command with options
5. Complete a directory path

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 8: Screen Output Control

**Problem:**
1. Run a command with lots of output
2. Pause the output (Ctrl+S)
3. Resume the output (Ctrl+Q)
4. Clear the screen (Ctrl+L)
5. Send EOF to exit (Ctrl+D)

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 9: Complex Editing

**Problem:**
1. Type a complex command with typos
2. Use shortcuts to fix the typos
3. Cut and paste parts of the command
4. Navigate to specific words
5. Execute the corrected command

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Exercise 10: Advanced History

**Problem:**
1. Execute several commands
2. Use !n to execute a specific command by number
3. Use !string to execute last command starting with string
4. Use !* to reuse all arguments from last command
5. Use history command to view your command history

**Your solution:**

```bash
# Practice these shortcuts
```

---

## Solutions

<details>
<summary>Click to reveal solutions</summary>

### Solution 1
```bash
# Type: echo "hello world this is a long command"
# Ctrl+A - goes to start
# Ctrl+E - goes to end
# Ctrl+B - moves left
# Ctrl+F - moves right
# Ctrl+L - clears screen
```

### Solution 2
```bash
# Type: ls -la /home/user/documents
# Alt+B - moves left by word
# Alt+F - moves right by word
# Navigate between words to edit
```

### Solution 3
```bash
# Type: echo "hello world"
# Ctrl+U - cuts to start
# Ctrl+Y - pastes back
# Ctrl+K - cuts to end
# Ctrl+W - cuts previous word
# Ctrl+Y - pastes
```

### Solution 4
```bash
# Execute: ls, pwd, whoami, date
# Ctrl+P or Up - previous command
# Ctrl+N or Down - next command
# Ctrl+R - search history
# Type: ls to find ls command
```

### Solution 5
```bash
# Execute: ls /home/user
# !! - repeats: ls /home/user
# Execute: echo "hello world"
# !$ - reuses: world
# If you typed: gir status
# ^gir^git - executes: git status
```

### Solution 6
```bash
# Execute: sleep 100
# Ctrl+Z - suspends
# bg - resumes in background
# fg - brings to foreground
# Ctrl+C - cancels
```

### Solution 7
```bash
# Type: ech (press Tab) -> echo
# Type: /hom (press Tab) -> /home/
# Type: /etc/pas (press Tab Tab) -> shows passwd
# Type: ls -- (press Tab Tab) -> shows options
```

### Solution 8
```bash
# Execute: ls -R / (lots of output)
# Ctrl+S - pauses
# Ctrl+Q - resumes
# Ctrl+L - clears
# In empty shell, Ctrl+D - exits
```

### Solution 9
```bash
# Type: ech "hello wrold" (with typos)
# Use navigation to move to typos
# Fix them
# Use Ctrl+U/Ctrl+K to cut/paste
# Execute corrected command
```

### Solution 10
```bash
# Execute: ls, pwd, whoami, date
# history - shows all commands with numbers
# !3 - executes command #3
# !wh - executes last command starting with "wh"
# Execute: echo arg1 arg2 arg3
# !* - echoes: arg1 arg2 arg3
```

</details>
