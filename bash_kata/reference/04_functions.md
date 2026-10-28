# Functions Reference

This reference covers bash functions including definition, parameters, return values, and scoping.

## Table of Contents

1. [Function Basics](#function-basics)
2. [Function Parameters](#function-parameters)
3. [Return Values](#return-values)
4. [Variable Scope](#variable-scope)
5. [Function Libraries](#function-libraries)
6. [Advanced Function Patterns](#advanced-function-patterns)

---

## Function Basics

### Defining Functions

```bash
# Method 1: function keyword
function greet {
    echo "Hello, World!"
}

# Method 2: parentheses (preferred)
greet() {
    echo "Hello, World!"
}

# One-line function
greet() { echo "Hello, World!"; }
```

### Calling Functions

```bash
# Define function
greet() {
    echo "Hello, World!"
}

# Call function
greet

# Call multiple times
greet
greet
```

### Function Naming

```bash
# Valid names
my_function() { echo "valid"; }
myFunction() { echo "valid"; }
_func() { echo "valid"; }

# Invalid names
123function() { echo "invalid"; }    # Cannot start with number
my-function() { echo "invalid"; }    # Hyphens not allowed
```

---

## Function Parameters

### Positional Parameters

```bash
# Function with parameters
greet_person() {
    echo "Hello, $1!"
    echo "Your age is $2"
}

# Call with arguments
greet_person "Alice" 25
# Output:
# Hello, Alice!
# Your age is 25
```

### Accessing All Parameters

```bash
show_args() {
    echo "First arg: $1"
    echo "Second arg: $2"
    echo "All args: $@"
    echo "All args as string: $*"
    echo "Number of args: $#"
}

show_args "a" "b" "c"
```

### Shifting Parameters

```bash
shift_args() {
    echo "First: $1"
    shift                    # Shift parameters left
    echo "New first: $1"
    shift 2                   # Shift by 2
    echo "New first: $1"
}

shift_args "a" "b" "c" "d"
```

### Default Parameters

```bash
greet() {
    local name=${1:-"Guest"}
    echo "Hello, $name!"
}

greet                        # "Hello, Guest!"
greet "Alice"                # "Hello, Alice!"
```

### Variable Number of Arguments

```bash
sum_all() {
    local sum=0
    for num in "$@"; do
        ((sum += num))
    done
    echo $sum
}

sum_all 1 2 3 4 5           # 15
```

---

## Return Values

### Return Status (Exit Code)

```bash
# Return exit code (0-255)
is_even() {
    if [ $(($1 % 2)) -eq 0 ]; then
        return 0            # Success
    else
        return 1            # Failure
    fi
}

is_even 4
if [ $? -eq 0 ]; then
    echo "Even"
else
    echo "Odd"
fi
```

### Capturing Return Value

```bash
is_even() {
    if [ $(($1 % 2)) -eq 0 ]; then
        return 0
    else
        return 1
    fi
}

# Capture in variable
is_even 4
result=$?

if [ $result -eq 0 ]; then
    echo "Even"
fi
```

### Returning Values via stdout

```bash
# Return value by printing to stdout
get_current_time() {
    date +%H:%M:%S
}

# Capture output
current_time=$(get_current_time)
echo "Current time: $current_time"
```

### Returning Multiple Values

```bash
get_coordinates() {
    echo "10"
    echo "20"
}

# Capture both values
read x y < <(get_coordinates)
echo "X: $x, Y: $y"
```

---

## Variable Scope

### Local Variables

```bash
# Local variables only exist within function
increment() {
    local count=0
    ((count++))
    echo "Inside function: $count"
}

increment
increment
echo "Outside function: $count"    # Empty (count doesn't exist)
```

### Global Variables

```bash
# Variables without 'local' are global
count=0

increment() {
    count=$((count + 1))
    echo "Inside: $count"
}

increment
echo "Outside: $count"           # 1
```

### Scope Examples

```bash
global_var="global"

test_scope() {
    local local_var="local"
    echo "Inside - global: $global_var"
    echo "Inside - local: $local_var"
}

test_scope
echo "Outside - global: $global_var"
echo "Outside - local: $local_var"    # Empty
```

### Readonly Variables in Functions

```bash
set_value() {
    readonly readonly_var="value"
    readonly_var="new"                  # Error
}
```

---

## Function Libraries

### Creating a Library File

```bash
# In mylib.sh
greet() {
    echo "Hello, $1!"
}

add() {
    echo $(($1 + $2))
}

is_positive() {
    [ $1 -gt 0 ]
}
```

### Sourcing a Library

```bash
# Source the library
source ./mylib.sh
# or
. ./mylib.sh

# Use functions from library
greet "Alice"
add 5 3
```

### Library with Conditional Loading

```bash
# Load library only if not already loaded
if [ -z "$MYLIB_LOADED" ]; then
    source ./mylib.sh
    export MYLIB_LOADED=1
fi
```

---

## Advanced Function Patterns

### Recursive Functions

```bash
factorial() {
    if [ $1 -le 1 ]; then
        echo 1
    else
        local prev=$(factorial $(($1 - 1)))
        echo $(($1 * prev))
    fi
}

result=$(factorial 5)
echo "Factorial of 5: $result"    # 120
```

### Function with Array Parameter

```bash
print_array() {
    local arr=("$@")
    for item in "${arr[@]}"; do
        echo "$item"
    done
}

fruits=("apple" "banana" "cherry")
print_array "${fruits[@]}"
```

### Passing Arrays by Reference

```bash
process_array() {
    local -n arr=$1               # Nameref (bash 4.3+)
    for i in "${!arr[@]}"; do
        arr[$i]="${arr[$i]}_processed"
    done
}

my_array=("a" "b" "c")
process_array my_array
echo "${my_array[@]}"            # a_processed b_processed c_processed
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

### Command Wrapper Function

```bash
safe_rm() {
    for file in "$@"; do
        if [ -f "$file" ]; then
            echo "Removing $file"
            rm "$file"
        else
            echo "Skipping $file (not a file)"
        fi
    done
}

safe_rm file1.txt file2.txt
```

---

## Function Best Practices

### Use Local Variables

```bash
# Good
count() {
    local count=0
    # ...
}

# Avoid (pollutes global namespace)
count() {
    count=0
    # ...
}
```

### Validate Parameters

```bash
divide() {
    if [ $# -ne 2 ]; then
        echo "Usage: divide <num1> <num2>"
        return 1
    fi

    if [ $2 -eq 0 ]; then
        echo "Error: Division by zero"
        return 1
    fi

    echo $(($1 / $2))
}
```

### Use Meaningful Names

```bash
# Good
calculate_average() { ... }

# Avoid
calc() { ... }
```

### Document Functions

```bash
# Description: Calculate the factorial of a number
# Parameters: $1 - Number to calculate factorial for
# Returns: Factorial value (printed to stdout)
factorial() {
    # ...
}
```

---

## Summary of Key Concepts

1. **Function Definition**: `name() { commands; }` or `function name { commands; }`
2. **Calling**: Just use function name: `greet`
3. **Parameters**: `$1`, `$2`, `$@`, `$#`, `$*`
4. **Return Status**: `return 0` (success) or `return 1` (failure)
5. **Return Values**: Print to stdout and capture with `$(function)`
6. **Local Variables**: `local var=value` (function scope only)
7. **Global Variables**: Variables without `local` (available everywhere)
8. **Default Parameters**: `${1:-"default"}`
9. **Recursive Functions**: Functions that call themselves
10. **Libraries**: Source external files with `source` or `.`
