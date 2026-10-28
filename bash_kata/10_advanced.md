# Bash Kata: Advanced

**Topics:** Advanced patterns, traps, debugging, best practices

---

## Exercise 1: Set options for debugging

**Problem:** Write a script that:
- Exits on error
- Exits on undefined variable
- Prints each command before executing

Test it by trying to use an undefined variable.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: Command line argument parsing

**Problem:** Create a script that accepts:
- `-h` or `--help`: Print help message
- `-v` or `--verbose`: Enable verbose mode
- `-f` or `--file`: Accept a filename argument

Parse these arguments using a while loop and case statement.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: Here document with variable expansion

**Problem:** Create a here document that:
- Expands variables
- Includes the current date
- Includes a variable name

Write it to a file and display the content.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Function library sourcing

**Problem:** Create a separate file called `mylib.sh` with a function `greet`. Source it in this script and call the function.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Temporary file handling

**Problem:** Create a temporary file using mktemp. Write data to it, read it back, then delete it. Use a trap to ensure cleanup on exit.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Pattern matching with case

**Problem:** Use case with pattern matching to validate:
- Email addresses (simple check for @)
- Phone numbers (simple check for digits)
- URLs (simple check for http/https)

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: String manipulation with parameter expansion

**Problem:** Given a file path `/home/user/documents/file.txt`:
- Extract the directory
- Extract the filename
- Extract the extension
- Remove the extension

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: Arithmetic with base conversion

**Problem:** Convert:
- Decimal 255 to binary
- Binary 1010 to decimal
- Hex FF to decimal

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 9: Reading from multiple sources

**Problem:** Create a script that reads from:
- Standard input if no arguments
- A file if a filename is provided as argument

Print the input line by line.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 10: Advanced error handling

**Problem:** Create a function that:
- Takes a command as argument
- Executes it
- Captures stdout and stderr separately
- Returns the exit status
- Prints success/failure message

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 11: Parallel processing with xargs

**Problem:** Create a list of files. Use xargs to process them in parallel (with -P flag) with a simple command.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 12: Debugging with set -x

**Problem:** Write a function with set -x to debug. Call the function and observe the debug output. Disable debugging after the function.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 13: Associative array as lookup table

**Problem:** Create an associative array mapping month numbers to names. Accept a month number as input and print the month name.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 14: Subshell environment

**Problem:** Demonstrate that variables changed in a subshell don't affect the parent. Set a variable, change it in a subshell `( )`, then print it in the parent.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 15: Best practices: Script template

**Problem:** Create a script template with:
- Shebang
- Set options
- Description
- Usage function
- Main function
- Entry point

**Your solution:**

```bash
# Write your solution here
```

---

## Solutions

<details>
<summary>Click to reveal solutions</summary>

### Solution 1
```bash
set -e
set -u
set -x
echo $undefined_var
```

### Solution 2
```bash
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            echo "Usage: $0 [options]"
            echo "Options:"
            echo "  -h, --help    Show help"
            echo "  -v, --verbose Enable verbose mode"
            echo "  -f, --file    Specify filename"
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

### Solution 3
```bash
name="Alex"
cat > output.txt << EOF
Current date: $(date)
Your name: $name
This is a here document
EOF
cat output.txt
```

### Solution 4
```bash
# In mylib.sh:
# greet() { echo "Hello from library!"; }
source ./mylib.sh
greet
```

### Solution 5
```bash
temp_file=$(mktemp)
trap "rm -f $temp_file" EXIT
echo "Temporary data" > $temp_file
cat $temp_file
```

### Solution 6
```bash
input="user@example.com"
case $input in
    *@*)
        echo "Looks like an email"
        ;;
    *[0-9]*)
        echo "Contains digits"
        ;;
    http*://*)
        echo "Looks like a URL"
        ;;
    *)
        echo "Unknown pattern"
        ;;
esac
```

### Solution 7
```bash
path="/home/user/documents/file.txt"
dir="${path%/*}"
filename="${path##*/}"
extension="${filename##*.}"
name_no_ext="${filename%.*}"
echo "Dir: $dir"
echo "Filename: $filename"
echo "Extension: $extension"
echo "Name without ext: $name_no_ext"
```

### Solution 8
```bash
echo "255 in binary: $((2#101010))"
echo "1010 in decimal: $((2#1010))"
echo "FF in decimal: $((16#FF))"
```

### Solution 9
```bash
if [ $# -eq 0 ]; then
    while IFS= read -r line; do
        echo "$line"
    done
else
    while IFS= read -r line; do
        echo "$line"
    done < "$1"
fi
```

### Solution 10
```bash
run_command() {
    local cmd="$1"
    local output
    local error
    output=$($cmd 2> >(cat >&2))
    local status=$?
    if [ $status -eq 0 ]; then
        echo "Success: $cmd"
    else
        echo "Failed: $cmd (exit code: $status)"
    fi
    return $status
}
run_command "ls"
run_command "ls /nonexistent"
```

### Solution 11
```bash
echo -e "file1\nfile2\nfile3" > files.txt
cat files.txt | xargs -P 3 -I {} echo "Processing {}"
```

### Solution 12
```bash
debug_func() {
    set -x
    echo "Debugging started"
    x=5
    y=10
    echo $((x + y))
    set +x
}
debug_func
```

### Solution 13
```bash
declare -A months
months[1]="January"
months[2]="February"
months[3]="March"
month_num=2
echo "Month $month_num is ${months[$month_num]}"
```

### Solution 14
```bash
myvar="original"
(myvar="changed"; echo "In subshell: $myvar")
echo "In parent: $myvar"
```

### Solution 15
```bash
#!/bin/bash
set -euo pipefail

# Description: Script template
# Usage: ./script.sh [options]

usage() {
    echo "Usage: $0 [options]"
    exit 1
}

main() {
    echo "Main function"
}

main "$@"
```

</details>
