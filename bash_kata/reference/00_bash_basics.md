# Bash Basics Reference

This reference covers fundamental bash concepts needed for basic command line operations.

## Table of Contents

1. [Directory Navigation](#directory-navigation)
2. [File Operations](#file-operations)
3. [File Permissions](#file-permissions)
4. [Wildcards and Pattern Matching](#wildcards-and-pattern-matching)
5. [Command Chaining](#command-chaining)
6. [Common Commands](#common-commands)

---

## Directory Navigation

### pwd - Print Working Directory

Shows the current directory path.

```bash
pwd
# Output: /home/user/documents
```

### cd - Change Directory

Navigate to different directories.

```bash
# Go to home directory
cd

# Go to specific directory
cd /path/to/directory

# Go up one level
cd ..

# Go to previous directory
cd -
```

### mkdir - Make Directory

Create new directories.

```bash
# Create single directory
mkdir dirname

# Create nested directories (create parent directories if needed)
mkdir -p parent/child/grandchild

# Create multiple directories at once
mkdir dir1 dir2 dir3

# Create directories with brace expansion
mkdir {data,logs,scripts}
```

### ls - List Directory Contents

List files and directories.

```bash
# Basic listing
ls

# Detailed listing (permissions, owner, size, date)
ls -l

# List all files including hidden ones
ls -a

# List with human-readable sizes
ls -lh

# List directories only
ls -d */

# Sort by modification time (newest first)
ls -lt
```

---

## File Operations

### touch - Create Empty Files

Create new empty files or update timestamps.

```bash
# Create single file
touch filename.txt

# Create multiple files
touch file1.txt file2.txt file3.txt

# Create files with brace expansion
touch log{1..5}.txt  # Creates log1.txt through log5.txt
```

### cp - Copy Files/Directories

Copy files and directories.

```bash
# Copy file to new location
cp source.txt destination.txt

# Copy file to directory
cp file.txt /path/to/directory/

# Copy directory recursively
cp -r source_dir/ destination_dir/

# Copy with verbose output
cp -v source.txt destination.txt

# Preserve attributes (permissions, timestamps)
cp -p source.txt destination.txt
```

### mv - Move/Rename Files

Move or rename files and directories.

```bash
# Rename file
mv oldname.txt newname.txt

# Move file to directory
mv file.txt /path/to/directory/

# Move directory
mv old_dir/ new_dir/

# Move multiple files to directory
mv file1.txt file2.txt /path/to/directory/
```

### rm - Remove Files/Directories

Delete files and directories.

```bash
# Remove file
rm file.txt

# Remove multiple files
rm file1.txt file2.txt

# Remove directory (must be empty)
rm directory/

# Remove directory and contents recursively
rm -r directory/

# Force removal without confirmation
rm -f file.txt

# Interactive removal (asks for confirmation)
rm -i file.txt
```

### cat - Concatenate and Display Files

Display file contents or concatenate files.

```bash
# Display file content
cat file.txt

# Display multiple files
cat file1.txt file2.txt

# Number lines
cat -n file.txt

# Display with line endings visible
cat -A file.txt
```

---

## File Permissions

### chmod - Change Mode (Permissions)

Modify file permissions.

```bash
# Symbolic mode
chmod +x script.sh      # Make executable
chmod +r file.txt        # Make readable
chmod +w file.txt        # Make writable
chmod -x script.sh       # Remove execute permission

# Numeric mode (octal)
chmod 755 script.sh      # rwxr-xr-x (owner: rwx, group: r-x, others: r-x)
chmod 644 file.txt        # rw-r--r-- (owner: rw-, group: r--, others: r--)
chmod 777 file.txt        # rwxrwxrwx (full permissions for all)

# Recursive permission change
chmod -R 755 directory/
```

### Permission Breakdown

- **Read (r)**: 4 - Can read file contents or list directory
- **Write (w)**: 2 - Can modify file or create/delete in directory
- **Execute (x)**: 1 - Can execute file or enter directory

**Numeric values:**
- 7 = 4+2+1 = rwx
- 6 = 4+2 = rw-
- 5 = 4+1 = r-x
- 4 = 4 = r--
- 0 = none

### ls -l Output Interpretation

```
-rwxr-xr-- 1 user group 1234 Jan 15 10:30 file.txt
││││││││  │  │    │      │    │    │      │
││││││││  │  │    │      │    │    │      └─ Filename
││││││││  │  │    │      │    │    └──────── Modification time
││││││││  │  │    │      │    └──────────── Size in bytes
││││││││  │  │    │      └───────────────── Group
││││││││  │  │    └──────────────────────── Owner
││││││││  │  └────────────────────────────── Number of hard links
││││││││  └───────────────────────────────── File type (-=file, d=directory, l=symlink)
││││││└───────────────────────────────────── Others permissions
│││││└────────────────────────────────────── Group permissions
│││└─────────────────────────────────────── Owner permissions
││└──────────────────────────────────────── Execute (others)
│└───────────────────────────────────────── Write (others)
└────────────────────────────────────────── Read (others)
```

---

## Wildcards and Pattern Matching

### * - Asterisk (Match any characters)

```bash
# Match all files
ls *

# Match all .txt files
ls *.txt

# Match files starting with "log"
ls log*

# Match all files in any directory
ls /*/
```

### ? - Question Mark (Match single character)

```bash
# Match files with single character before .txt
ls ?.txt

# Match files with exactly 3 characters
ls ???
```

### [] - Character Class (Match specific characters)

```bash
# Match files with a, b, or c as first character
ls [abc]*.txt

# Match log1.txt, log2.txt, log3.txt
ls log[123].txt

# Match log2.txt, log3.txt, log4.txt
ls log[2-4].txt

# Match uppercase letters
ls [A-Z]*

# Match digits
ls [0-9]*
```

### [!] - Negated Character Class

```bash
# Match files NOT starting with a, b, or c
ls [!abc]*

# Match files not ending with .txt
ls *[!.txt]
```

### Brace Expansion

```bash
# Create multiple files/directories
touch file{1..5}.txt        # file1.txt, file2.txt, file3.txt, file4.txt, file5.txt
mkdir dir{a,b,c}            # dira, dirb, dirc

# Generate sequences
echo {1..10}                # 1 2 3 4 5 6 7 8 9 10
echo {a..z}                 # a b c ... z

# Combine patterns
echo {a,b}{1,2}             # a1 a2 b1 b2
```

---

## Command Chaining

### ; - Semicolon (Execute sequentially)

Execute commands regardless of previous command's success.

```bash
cd /tmp; ls; pwd
```

### && - AND (Execute if previous succeeded)

Execute next command only if previous succeeded (exit code 0).

```bash
cd /tmp && ls              # ls only runs if cd succeeds
mkdir test && cd test      # cd only runs if mkdir succeeds
```

### || - OR (Execute if previous failed)

Execute next command only if previous failed (non-zero exit code).

```bash
cd /nonexistent || echo "Directory not found"
```

### | - Pipe (Pass output to next command)

Pass stdout of one command as stdin to another.

```bash
ls | grep ".txt"
cat file.txt | grep "error"
ps aux | grep bash
```

### Combining Chaining Operators

```bash
# Try command, if fails run alternative
command1 || command2

# Run command1, if succeeds run command2, otherwise command3
command1 && command2 || command3

# Always run cleanup
command; cleanup_command
```

---

## Common Commands

### echo - Print to Standard Output

```bash
echo "Hello World"
echo -e "Line1\nLine2"       # Enable escape sequences
echo -n "No newline"        # Don't add newline
```

### date - Display/Set Date and Time

```bash
date                        # Current date and time
date +"%Y-%m-%d"           # Custom format: 2024-01-15
date +"%H:%M:%S"           # Time only: 14:30:45
```

### whoami - Print Current Username

```bash
whoami                     # Current user
```

### wc - Word, Line, Character Count

```bash
wc file.txt                # Count lines, words, characters
wc -l file.txt             # Count lines only
wc -w file.txt             # Count words only
wc -c file.txt             # Count characters only
```

### head/tail - Display Beginning/End of File

```bash
head file.txt               # First 10 lines
head -n 5 file.txt         # First 5 lines
tail file.txt              # Last 10 lines
tail -n 5 file.txt         # Last 5 lines
tail -f file.txt           # Follow file as it grows (useful for logs)
```

---

## Summary of Key Concepts

1. **Navigation**: Use `cd`, `pwd`, `ls` to move around and see files
2. **File Operations**: `touch`, `cp`, `mv`, `rm` for creating, copying, moving, deleting
3. **Permissions**: `chmod` with symbolic (+x) or numeric (755) modes
4. **Wildcards**: `*`, `?`, `[]` for pattern matching files
5. **Brace Expansion**: `{}` for generating sequences
6. **Command Chaining**: `;`, `&&`, `||`, `|` for combining commands
7. **Redirection**: `>`, `>>` for output redirection (covered in File Operations kata)
