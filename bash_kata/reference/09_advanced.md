# Advanced Bash Reference

This reference covers advanced bash topics including debugging, argument parsing, best practices, and advanced patterns.

## Table of Contents

1. [Script Options](#script-options)
2. [Argument Parsing](#argument-parsing)
3. [Debugging](#debugging)
4. [Best Practices](#best-practices)
5. [Advanced Patterns](#advanced-patterns)
6. [Error Handling](#error-handling)
7. [Performance](#performance)

---

## Script Options

### Set Options

```bash
# Exit on error
set -e

# Exit on undefined variable
set -u

# Print each command before executing
set -x

# Pipe failure causes exit
set -o pipefail

# Combined options
set -euo pipefail
```

### Option Descriptions

```bash
-e      # Exit immediately if command exits with non-zero status
-u      # Treat unset variables as error
-x      # Print commands and their arguments as executed
-o pipefail  # Return value of pipeline is status of last command to exit with non-zero
-n      # Read commands but don't execute (dry run)
```

### Disabling Options

```bash
# Disable specific option
set +e

# Disable temporarily
set +x
command
set -x
```

### Local Options

```bash
# Options only in function
myfunc() {
    local -
    set -x
    # commands
    set +x
}
```

---

## Argument Parsing

### Basic Argument Parsing

```bash
#!/bin/bash

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            echo "Usage: $0 [options]"
            exit 0
            ;;
        -v|--verbose)
            verbose=true
            shift
            ;;
        -f|--file)
            filename="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done
```

### Using getopts

```bash
#!/bin/bash

while getopts "hvf:" opt; do
    case $opt in
        h)
            echo "Help message"
            exit 0
            ;;
        v)
            verbose=true
            ;;
        f)
            filename="$OPTARG"
            ;;
        \?)
            echo "Invalid option: -$OPTARG"
            exit 1
            ;;
    esac
done
```

### Using getopt (Long Options)

```bash
#!/bin/bash

# Parse arguments
TEMP=$(getopt -o hvf: --long help,verbose,file: -n "$0" -- "$@")

eval set -- "$TEMP"

while true; do
    case "$1" in
        -h|--help)
            echo "Help"
            exit 0
            ;;
        -v|--verbose)
            verbose=true
            shift
            ;;
        -f|--file)
            filename="$2"
            shift 2
            ;;
        --)
            shift
            break
            ;;
        *)
            echo "Internal error"
            exit 1
            ;;
    esac
done
```

### Positional Arguments

```bash
#!/bin/bash

# Check for required arguments
if [ $# -lt 2 ]; then
    echo "Usage: $0 <arg1> <arg2>"
    exit 1
fi

arg1=$1
arg2=$2

# Handle remaining arguments
shift 2
remaining_args="$@"
```

---

## Debugging

### Enable Debugging

```bash
# Print each command
set -x

# Disable debugging
set +x

# Debug specific section
debug_section() {
    set -x
    # commands to debug
    set +x
}
```

### Debug Output

```bash
# Custom debug function
debug() {
    if [ "$DEBUG" = "true" ]; then
        echo "[DEBUG] $*" >&2
    fi

    debug "Variable value: $var"
}

# Enable with environment variable
DEBUG=true ./script.sh
```

### Bash Debugger (bashdb)

```bash
# Install bashdb
sudo apt-get install bashdb

# Run script with debugger
bashdb script.sh

# Common commands
step                    # Step through
next                    # Next line
print $var             # Print variable
break 10               # Set breakpoint at line 10
continue               # Continue execution
quit                   # Quit debugger
```

### Verbose Mode

```bash
#!/bin/bash

verbose=false

# Enable verbose with -v flag
while getopts "v" opt; do
    case $opt in
        v) verbose=true ;;
    esac
done

if $verbose; then
    echo "Running in verbose mode"
fi
```

### Error Tracing

```bash
# Print line number on error
trap 'echo "Error on line $LINENO"' ERR

# Full error handler
error_handler() {
    echo "Error occurred in script at line: $1"
    echo "Exit code: $2"
}

trap 'error_handler $LINENO $?' ERR
```

---

## Best Practices

### Script Template

```bash
#!/bin/bash
set -euo pipefail

# Description: Script description
# Usage: ./script.sh [options]
# Author: Your Name
# Date: YYYY-MM-DD

# Variables
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LOG_FILE="/var/log/script.log"

# Functions
usage() {
    echo "Usage: $0 [options]"
    echo "Options:"
    echo "  -h, --help    Show this help"
    exit 1
}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOG_FILE"
}

cleanup() {
    log "Cleaning up..."
    rm -f /tmp/tempfile
}

# Trap cleanup
trap cleanup EXIT

# Main function
main() {
    log "Script started"
    # Main logic here
    log "Script completed"
}

# Entry point
main "$@"
```

### Use Readonly Variables

```bash
# Constants
readonly MAX_RETRIES=3
readonly TIMEOUT=30
readonly CONFIG_FILE="/etc/config"

# Cannot be modified
MAX_RETRIES=5    # Error
```

### Use Local Variables in Functions

```bash
myfunction() {
    local var="value"
    # var is local to this function
}
```

### Quote Variables

```bash
# Always quote variables
var="hello world"
echo "$var"          # Good
echo $var            # Bad (word splitting)

# Arrays
arr=("a b" "c d")
for item in "${arr[@]}"; do
    echo "$item"     # Good
done
```

### Use [[ ]] for Tests

```bash
# Preferred
if [[ $var == "value" ]]; then
    echo "Match"
fi

# Avoid (legacy)
if [ $var = "value" ]; then
    echo "Match"
fi
```

### Check Command Success

```bash
# Check before using
if command -v program >/dev/null 2>&1; then
    echo "Program exists"
else
    echo "Program not found"
    exit 1
fi
```

### Use Meaningful Names

```bash
# Good
calculate_average() { ... }
max_retries=3

# Avoid
calc() { ... }
n=3
```

---

## Advanced Patterns

### Here Document with Variable Expansion

```bash
name="Alice"
cat << EOF
Hello, $name
Current directory: $PWD
Date: $(date)
EOF
```

### Here Document without Expansion

```bash
cat << 'EOF'
This is literal.
Variables are NOT expanded: $name
EOF
```

### Process Substitution

```bash
# Compare command outputs
diff <(ls dir1) <(ls dir2)

# Read from command
while IFS= read -r line; do
    echo "$line"
done < <(find . -name "*.txt")
```

### Subshell Isolation

```bash
# Variables in subshell don't affect parent
var="original"
(
    var="changed"
    echo "In subshell: $var"
)
echo "In parent: $var"    # Still "original"
```

### Command Grouping

```bash
# Execute in subshell
(cd /tmp; ls)             # Original directory unchanged

# Execute in current shell
{ cd /tmp; ls; }          # Directory changed
```

### Arithmetic with Different Bases

```bash
# Binary to decimal
echo $((2#1010))          # 10

# Hex to decimal
echo $((16#FF))           # 255

# Octal to decimal
echo $((8#77))            # 63

# Decimal to binary (echo in binary)
echo "obase=2; 10" | bc  # 1010
```

### String Manipulation

```bash
path="/home/user/documents/file.txt"

# Extract directory
dir="${path%/*}"         # /home/user/documents

# Extract filename
filename="${path##*/}"   # file.txt

# Extract extension
ext="${filename##*.}"    # txt

# Remove extension
name_no_ext="${filename%.*}"  # file
```

### Associative Array as Lookup

```bash
declare -A months
months[1]="January"
months[2]="February"
months[3]="March"

month_num=2
echo "${months[$month_num]}"  # February
```

### Function as Callback

```bash
process_items() {
    local callback=$1
    shift
    for item in "$@"; do
        $callback "$item"
    done
}

to_upper() {
    echo "${1^^}"
}

process_items to_upper "hello" "world"
```

---

## Error Handling

### Check Command Exit Status

```bash
# Method 1: if
if command; then
    echo "Success"
else
    echo "Failed"
fi

# Method 2: exit status
command
status=$?
if [ $status -ne 0 ]; then
    echo "Failed with status $status"
fi

# Method 3: &&
command && echo "Success" || echo "Failed"
```

### Error Handler Function

```bash
error_exit() {
    echo "Error: $1" >&2
    exit "${2:-1}"
}

# Usage
command || error_exit "Command failed"
```

### Try-Catch Pattern

```bash
try() {
    "$@" || ((TRY_STATUS++))
}

# Usage
TRY_STATUS=0
try command1
try command2

if [ $TRY_STATUS -ne 0 ]; then
    echo "Some commands failed"
fi
```

### Validate Input

```bash
validate_number() {
    local num=$1
    if ! [[ "$num" =~ ^[0-9]+$ ]]; then
        echo "Error: $num is not a number"
        return 1
    fi
}

validate_number "123" || exit 1
```

### Safe File Operations

```bash
# Check file exists before reading
if [ -f "$file" ]; then
    content=$(< "$file")
else
    echo "Error: File not found"
    exit 1
fi

# Check directory exists before writing
if [ -d "$dir" ]; then
    echo "data" > "$dir/file.txt"
else
    echo "Error: Directory not found"
    exit 1
fi
```

---

## Performance

### Avoid External Commands

```bash
# Slow (external command)
length=$(echo "$string" | wc -c)

# Fast (built-in)
length=${#string}

# Slow
if [ $(echo $? ) -eq 0 ]; then

# Fast
if [ $? -eq 0 ]; then
```

### Use Built-in String Operations

```bash
# Slow
substring=$(echo "$string" | cut -c1-5)

# Fast
substring=${string:0:5}
```

### Minimize Subshells

```bash
# Slow (creates subshell for each)
for file in $(ls *.txt); do
    process "$file"
done

# Fast (uses glob)
for file in *.txt; do
    process "$file"
done
```

### Use Arrays Instead of String Manipulation

```bash
# Slow
files=$(ls)
for file in $files; do
    process "$file"
done

# Fast
files=(*)
for file in "${files[@]}"; do
    process "$file"
done
```

### Batch Operations

```bash
# Slow (one process per file)
for file in *.txt; do
    gzip "$file"
done

# Fast (parallel)
find . -name "*.txt" -print0 | xargs -0 -P 4 gzip
```

### Avoid Unnecessary Pipes

```bash
# Slow
cat file.txt | grep "pattern"

# Fast
grep "pattern" file.txt
```

---

## Security

### Sanitize Input

```bash
# Remove dangerous characters
sanitize() {
    local input="$1"
    echo "$input" | tr -d ';&|<>`$()'
}

user_input=$(sanitize "$1")
```

### Avoid Eval

```bash
# Dangerous
eval "echo $user_input"

# Safe
echo "$user_input"
```

### Use Specific Paths

```bash
# Specify full paths
/bin/ls
/usr/bin/grep

# Or set PATH explicitly
PATH="/bin:/usr/bin"
```

### Check for Root

```bash
if [ "$EUID" -eq 0 ]; then
    echo "Don't run as root"
    exit 1
fi
```

### Temporary Files Safely

```bash
# Use mktemp
temp_file=$(mktemp)
chmod 600 "$temp_file"

# Clean up on exit
trap "rm -f $temp_file" EXIT
```

---

## Summary of Key Concepts

1. **Set Options**: `set -euo pipefail` for safer scripts
2. **Argument Parsing**: Use `getopts` or manual parsing with `case`
3. **Debugging**: `set -x` for tracing, `bashdb` for interactive debugging
4. **Best Practices**: Use readonly, local variables, quote variables
5. **Script Template**: Include shebang, set options, cleanup trap
6. **Process Substitution**: `<(command)` for command outputs as files
7. **Error Handling**: Check exit status, use error handlers
8. **Performance**: Use built-ins, avoid external commands when possible
9. **Security**: Sanitize input, avoid eval, use specific paths
10. **Traps**: Catch signals for cleanup and error handling
