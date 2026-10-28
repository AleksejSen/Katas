# File Operations Reference

This reference covers file I/O, redirection, pipes, and advanced file handling in bash.

## Table of Contents

1. [File Reading](#file-reading)
2. [File Writing](#file-writing)
3. [Redirection](#redirection)
4. [Pipes](#pipes)
5. [Here Documents](#here-documents)
6. [Here Strings](#here-strings)
7. [File Descriptors](#file-descriptors)
8. [Process Substitution](#process-substitution)

---

## File Reading

### Reading Entire File

```bash
# Using cat
cat file.txt

# Using less (interactive)
less file.txt

# Using head/tail
head file.txt                   # First 10 lines
tail file.txt                   # Last 10 lines
head -n 5 file.txt              # First 5 lines
tail -n 5 file.txt              # Last 5 lines
```

### Reading Line by Line

```bash
# Method 1: while loop with file
while IFS= read -r line; do
    echo "Line: $line"
done < file.txt

# Method 2: process substitution
while IFS= read -r line; do
    echo "Line: $line"
done < <(cat file.txt)

# With line numbers
line_num=1
while IFS= read -r line; do
    echo "$line_num: $line"
    ((line_num++))
done < file.txt
```

### Reading with Field Separation

```bash
# Read CSV-like data
while IFS=',' read -r name age city; do
    echo "Name: $name, Age: $age, City: $city"
done < data.csv
```

### Reading Specific Lines

```bash
# Read specific line
sed -n '3p' file.txt            # Line 3
sed -n '1,5p' file.txt          # Lines 1-5

# Read last line
tail -n 1 file.txt

# Read first line
head -n 1 file.txt
```

---

## File Writing

### Writing to Files

```bash
# Overwrite file (create if not exists)
echo "Hello" > file.txt

# Append to file
echo "World" >> file.txt

# Write multiple lines
cat > file.txt << EOF
Line 1
Line 2
Line 3
EOF
```

### Writing with Commands

```bash
# Write command output to file
date > timestamp.txt
ls > filelist.txt

# Append command output
echo "Log entry" >> log.txt
date >> log.txt
```

### Creating Empty Files

```bash
# Method 1: touch
touch empty.txt

# Method 2: redirection
> empty.txt

# Method 3: echo with nothing
echo -n > empty.txt
```

---

## Redirection

### Standard Output Redirection

```bash
# Redirect stdout to file (overwrite)
command > file.txt

# Redirect stdout to file (append)
command >> file.txt

# Redirect both stdout and stderr
command > file.txt 2>&1
# Or modern syntax
command &> file.txt
```

### Standard Error Redirection

```bash
# Redirect stderr to file
command 2> error.txt

# Redirect stderr to stdout
command 2>&1

# Redirect stderr to file, stdout to another
command > output.txt 2> error.txt
```

### Discarding Output

```bash
# Discard stdout
command > /dev/null

# Discard stderr
command 2> /dev/null

# Discard both
command > /dev/null 2>&1
# Or
command &> /dev/null
```

### Input Redirection

```bash
# Read from file
command < input.txt

# Example: read file into variable
content=$(< file.txt)
echo "$content"
```

### Combined Redirection

```bash
# Read from file, write to file
command < input.txt > output.txt

# Read from file, append errors
command < input.txt 2>> errors.txt

# Multiple commands to same file
{
    echo "Line 1"
    echo "Line 2"
    echo "Line 3"
} > output.txt
```

---

## Pipes

### Basic Pipe

```bash
# Pass stdout of command1 to stdin of command2
command1 | command2

# Example: find and count
ls | wc -l                      # Count files

# Example: search in files
cat file.txt | grep "pattern"
```

### Multiple Pipes

```bash
# Chain multiple commands
command1 | command2 | command3

# Example: filter, sort, count
ls | grep ".txt" | sort | wc -l

# Example: process pipeline
cat log.txt | grep "error" | awk '{print $3}' | sort | uniq
```

### Pipe to Multiple Commands

```bash
# Using tee (writes to file and stdout)
command | tee output.txt | another_command

# Example: save and process
ls | tee filelist.txt | grep ".txt"
```

### Pipe with Subshells

```bash
# Pipe to subshell
command | (command1; command2)

# Example
echo "hello" | (read x; echo "Got: $x")
```

---

## Here Documents

### Basic Here Document

```bash
cat << EOF
This is a here document.
It can span multiple lines.
Variables are expanded: $HOME
EOF
```

### Here Document with Variable Expansion

```bash
name="Alice"
cat << GREETING
Hello, $name!
Current directory: $PWD
GREETING
```

### Here Document without Expansion

```bash
cat << 'EOF'
This is a literal here document.
Variables are NOT expanded: $HOME
EOF
```

### Here Document with Indentation

```bash
# Tabs in document are stripped
cat <<- EOF
	Indented line
	Another indented line
EOF
```

### Here Document to File

```bash
cat > config.txt << EOF
key1=value1
key2=value2
key3=value3
EOF
```

### Here Document as Function Input

```bash
process_text() {
    while IFS= read -r line; do
        echo "Processing: $line"
    done
}

process_text << EOF
Line 1
Line 2
Line 3
EOF
```

---

## Here Strings

### Basic Here String

```bash
# Pass string to command
wc -w <<< "Hello World"         # Count words

# Example: base64 encode
base64 <<< "Hello World"

# Example: sort
sort <<< "zebra\napple\nbanana"
```

### Here String with Variables

```bash
text="Hello World"
wc -w <<< "$text"

# Example: check if variable matches pattern
if grep -q "pattern" <<< "$variable"; then
    echo "Match found"
fi
```

### Here String vs Echo Pipe

```bash
# Here string (preferred)
command <<< "string"

# Equivalent with echo
echo "string" | command
```

---

## File Descriptors

### Standard File Descriptors

```bash
0    # stdin (standard input)
1    # stdout (standard output)
2    # stderr (standard error)
3-9  # Custom file descriptors
```

### Opening Custom File Descriptors

```bash
# Open file for reading (fd 3)
exec 3< input.txt

# Open file for writing (fd 4)
exec 4> output.txt

# Open file for appending (fd 5)
exec 5>> append.txt
```

### Reading from File Descriptors

```bash
exec 3< input.txt
read -u 3 line                  # Read from fd 3
echo "Read: $line"
exec 3<&-                       # Close fd 3
```

### Writing to File Descriptors

```bash
exec 4> output.txt
echo "Line 1" >&4
echo "Line 2" >&4
exec 4>&-                       # Close fd 4
```

### Duplicating File Descriptors

```bash
# Duplicate stdout to fd 3
exec 3>&1

# Redirect stderr to stdout via fd
exec 2>&1
```

### Closing File Descriptors

```bash
# Close specific fd
exec 3<&-

# Close all custom fds
for fd in {3..9}; do
    eval "exec $fd<&-"
done
```

---

## Process Substitution

### Process Substitution for Input

```bash
# Use command output as file
diff <(command1) <(command2)

# Example: compare directories
diff <(ls dir1) <(ls dir2)

# Example: read from command
while IFS= read -r line; do
    echo "$line"
done < <(ls)
```

### Process Substitution for Output

```bash
# Write to command
command > >(another_command)

# Example: tee and process
ls > >(tee output.txt | grep ".txt")
```

### Named Pipes (Alternative)

```bash
# Create named pipe
mktemp -u                       # Get temp name
mkfifo /tmp/mypipe

# Write to pipe
command > /tmp/mypipe &

# Read from pipe
cat < /tmp/mypipe

# Clean up
rm /tmp/mypipe
```

---

## Advanced File Operations

### Reading Multiple Files

```bash
# Process multiple files
for file in *.txt; do
    while IFS= read -r line; do
        echo "$file: $line"
    done < "$file"
done
```

### Temporary Files

```bash
# Create temporary file
temp_file=$(mktemp)
echo "Temporary data" > $temp_file

# Use file
cat $temp_file

# Clean up
rm $temp_file

# Or with trap (auto-cleanup)
temp_file=$(mktemp)
trap "rm -f $temp_file" EXIT
echo "Data" > $temp_file
```

### File Locking

```bash
# Simple file locking
lockfile="/tmp/mylock.lock"

# Acquire lock
(
    flock -x 200
    # Critical section
    echo "Doing work..."
) 200>"$lockfile"
```

### Binary File Operations

```bash
# Read binary file
xxd binary.bin                 # Hex dump
xxd -r -p hex.txt > binary.bin # Reverse hex dump

# Compare binary files
cmp file1.bin file2.bin
```

---

## Summary of Key Concepts

1. **Reading Files**: `cat`, `while read`, `head`, `tail`
2. **Writing Files**: `>`, `>>`, `echo`, `cat`
3. **Redirection**: `>`, `>>`, `<`, `2>`, `2>&1`
4. **Pipes**: `|` for command chaining
5. **Here Documents**: `<< EOF ... EOF`
6. **Here Strings**: `<<< "string"`
7. **File Descriptors**: `exec 3<file`, `read -u 3`
8. **Process Substitution**: `<(command)`, `>(command)`
9. **Temporary Files**: `mktemp`
10. **Discarding Output**: `> /dev/null`
