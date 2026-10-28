# Variables Reference

This reference covers bash variables, environment variables, and string manipulation.

## Table of Contents

1. [Variable Basics](#variable-basics)
2. [Environment Variables](#environment-variables)
3. [String Manipulation](#string-manipulation)
4. [Command Substitution](#command-substitution)
5. [Arithmetic Operations](#arithmetic-operations)
6. [Default Values](#default-values)
7. [Special Variables](#special-variables)

---

## Variable Basics

### Defining Variables

```bash
# Basic assignment (no spaces around =)
name="John"
age=25

# Access variable value
echo $name
echo ${name}               # Safer form (clear boundaries)

# Variable with spaces (use quotes)
message="Hello World"

# Concatenation
greeting="Hello, $name!"
```

### Variable Naming Rules

- Must start with a letter or underscore
- Can contain letters, numbers, and underscores
- Case-sensitive (NAME and name are different)
- No spaces around the `=` sign

```bash
# Valid
my_var="value"
MY_VAR="value"
_var="value"
var123="value"

# Invalid
123var="value"             # Cannot start with number
my-var="value"             # Hyphens not allowed
my var="value"             # Spaces not allowed
```

### Readonly Variables

```bash
readonly var="value"
var="new value"            # Error: cannot assign
```

### Unsetting Variables

```bash
myvar="value"
unset myvar
echo $myvar                # Empty
```

---

## Environment Variables

### What are Environment Variables?

Environment variables are variables that are available to all child processes of the current shell.

### Viewing Environment Variables

```bash
# Print all environment variables
env
printenv

# Print specific variable
echo $HOME
echo $PATH
echo $USER

# Check if variable is set
echo ${VAR:-"default"}     # Use default if unset or null
echo ${VAR:="default"}     # Set to default if unset or null
```

### Common Environment Variables

```bash
$HOME       # User's home directory
$PATH       # List of directories to search for executables
$USER       # Current username
$SHELL      # Current shell path
$PWD        # Current working directory
$HOSTNAME   # System hostname
$LANG       # System language
$TERM       # Terminal type
```

### Setting Environment Variables

```bash
# Export variable (make available to child processes)
export MY_VAR="value"
echo $MY_VAR               # Available in current shell
# Available in child processes too

# Set for single command
MY_VAR="value" command

# Set persistently (add to ~/.bashrc or ~/.bash_profile)
export MY_VAR="value"
```

### Local vs Environment Variables

```bash
# Local variable (only in current shell)
local_var="value"

# Environment variable (exported to children)
export env_var="value"

# Difference:
local_var="value"
bash -c 'echo $local_var'      # Empty (not available to child)
export env_var="value"
bash -c 'echo $env_var'        # Prints "value" (available to child
                               #(new terminal or run source ./script.sh))
```

---

## String Manipulation

### String Length

```bash
str="Hello World"
echo ${#str}                  # 11
```

### Substring Extraction

```bash
str="Hello World"
echo ${str:0:5}               # "Hello" (start at 0, length 5)
echo ${str:6}                  # "World" (start at 6 to end)
echo ${str:6:3}               # "Wor" (start at 6, length 3)
```

### String Replacement

```bash
str="Hello World"
echo ${str/World/Bash}        # "Hello Bash" (replace first occurrence)
echo ${str//l/L}              # "HeLLo WorLd" (replace all occurrences)
```

### String Deletion

```bash
str="Hello World"
echo ${str#H}                 # "ello World" (delete shortest match from start)
echo ${str##*o}               # "rld" (delete longest match from start)
echo ${str%ld}                # "Hello Wor" (delete shortest match from end)
echo ${str%%o*}               # "Hell" (delete longest match from end)
```

### Case Conversion

```bash
str="Hello World"
echo ${str^^}                 # "HELLO WORLD" (to uppercase)
echo ${str,,}                 # "hello world" (to lowercase)
```

### Default Values

```bash
# Use default if unset
echo ${VAR:-"default"}        # "default" if VAR unset or null

# Set and use default if unset
echo ${VAR:="default"}        # Sets VAR to "default" if unset

# Use alternative if set
echo ${VAR:+"alternative"}    # "alternative" if VAR set and non-null

# Error if unset
echo ${VAR:?"Error message"}   # Error with message if VAR unset
```

---

## Command Substitution

### Syntax

```bash
# Modern syntax (preferred)
output=$(command)

# Older syntax (backticks - avoid if possible)
output=`command`
```

### Examples

```bash
# Store command output in variable
current_date=$(date)
echo $current_date

# Count files
file_count=$(ls | wc -l)
echo "Files: $file_count"

# Use in string
echo "Today is $(date +%Y-%m-%d)"

# Nested substitution
files_in_home=$(ls $(echo $HOME) | wc -l)
```

### Command Substitution with Pipes

```bash
# Command output with pipe
errors=$(cat log.txt | grep "error" | wc -l)
echo "Found $errors errors"

# Multiple commands
result=$(command1 && command2)
```

---

## Arithmetic Operations

### Arithmetic Expansion

```bash
# Syntax: $((expression))
result=$((5 + 3))
echo $result                  # 8

# With variables
x=10
y=5
echo $((x + y))               # 15
echo $((x - y))               # 5
echo $((x * y))               # 50
echo $((x / y))               # 2
echo $((x % y))               # 0 (modulus)
```

### Arithmetic Operators

```bash
+       # Addition
-       # Subtraction
*       # Multiplication
/       # Division (integer)
%       # Modulus (remainder)
**      # Exponentiation
```

### Increment/Decrement

```bash
x=5
((x++))                      # x = 6 (post-increment)
((++x))                      # x = 7 (pre-increment)
((x--))                      # x = 6 (post-decrement)
((--x))                      # x = 5 (pre-decrement)
```

### Compound Assignment

```bash
x=5
((x += 3))                   # x = 8
((x -= 2))                   # x = 6
((x *= 2))                   # x = 12
((x /= 3))                   # x = 4
```

### Comparison Operators

```bash
((5 > 3))                    # True
((5 == 5))                   # True
((5 != 3))                   # True
((5 >= 3))                   # True
((5 <= 10))                  # True
```

### let Command (Alternative)

```bash
let x=5+3
echo $x                      # 8

let x++
let x+=2
```

---

## Default Values

### Parameter Expansion

```bash
# ${var:-default} - Use default if unset or null
unset VAR
echo ${VAR:-"default"}       # "default"
VAR=""
echo ${VAR:-"default"}       # "default"
VAR="value"
echo ${VAR:-"default"}       # "value"

# ${var:=default} - Set to default if unset or null
unset VAR
echo ${VAR:="default"}       # "default" (and sets VAR)
echo $VAR                     # "default"

# ${var:+alternative} - Use alternative if set and non-null
VAR="value"
echo ${VAR:+"alternative"}   # "alternative"
VAR=""
echo ${VAR:+"alternative"}   # "" (empty)

# ${var:?error} - Error if unset or null
unset VAR
echo ${VAR:?"VAR not set"}   # Error: VAR not set
```

### Practical Examples

```bash
# Function with default parameter
greet() {
    local name=${1:-"Guest"}
    echo "Hello, $name!"
}
greet                        # "Hello, Guest!"
greet "Alice"                # "Hello, Alice!"

# Script with default config
CONFIG_FILE=${CONFIG_FILE:-"/etc/config"}
echo "Using config: $CONFIG_FILE"
```

---

## Special Variables

### Positional Parameters

```bash
$0       # Script name
$1       # First argument
$2       # Second argument
$@       # All arguments as separate words
$*       # All arguments as single word
$#       # Number of arguments
```

### Exit Status

```bash
$?       # Exit status of last command
# 0 = success
# 1-255 = failure
```

### Process Information

```bash
$$       # Current process ID (PID)
$!       # PID of last background command
$PPID    # Parent process ID
```

### Other Special Variables

```bash
$RANDOM  # Random number 0-32767
$SECONDS # Seconds since script started
$LINENO  # Current line number in script
$IFS     # Internal Field Separator
```

### Example: Script Arguments

```bash
#!/bin/bash
echo "Script name: $0"
echo "First arg: $1"
echo "Second arg: $2"
echo "All args: $@"
echo "Number of args: $#"
```

---

## Summary of Key Concepts

1. **Variable Assignment**: `name="value"` (no spaces around `=`)
2. **Access Variables**: `$name` or `${name}`
3. **Environment Variables**: `export VAR="value"` for child processes
4. **String Length**: `${#string}`
5. **Substring**: `${string:start:length}`
6. **String Replacement**: `${string/pattern/replacement}`
7. **Command Substitution**: `$(command)`
8. **Arithmetic**: `$((expression))`
9. **Default Values**: `${var:-default}`
10. **Special Variables**: `$0`, `$1`, `$?`, `$$`, etc.
