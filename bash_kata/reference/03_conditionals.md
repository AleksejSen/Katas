# Conditionals Reference

This reference covers bash conditional statements including if, case, and test operators.

## Table of Contents

1. [If Statements](#if-statements)
2. [Comparison Operators](#comparison-operators)
3. [File Test Operators](#file-test-operators)
4. [Case Statements](#case-statements)
5. [Logical Operators](#logical-operators)
6. [Conditional Patterns](#conditional-patterns)

---

## If Statements

### Basic If Statement

```bash
if condition; then
    # code to execute if condition is true
fi
```

### If-Else Statement

```bash
if condition; then
    # code if true
else
    # code if false
fi
```

### If-Elif-Else Statement

```bash
if condition1; then
    # code if condition1 is true
elif condition2; then
    # code if condition2 is true
else
    # code if all conditions are false
fi
```

### Nested If Statements

```bash
if condition1; then
    if condition2; then
        # code if both are true
    else
        # code if condition1 true, condition2 false
    fi
else
    # code if condition1 false
fi
```

---

## Comparison Operators

### Numeric Comparison

```bash
-eq      # Equal to
-ne      # Not equal to
-gt      # Greater than
-ge      # Greater than or equal to
-lt      # Less than
-le      # Less than or equal to
```

### Examples

```bash
a=10
b=5

if [ $a -eq $b ]; then
    echo "a equals b"
fi

if [ $a -gt $b ]; then
    echo "a is greater than b"
fi

if [ $a -ge 10 ]; then
    echo "a is greater than or equal to 10"
fi
```

### String Comparison

```bash
=       # Equal to
==      # Equal to (same as =)
!=      # Not equal to
<       # Less than (lexicographic)
>       # Greater than (lexicographic)
-z      # String is empty
-n      # String is not empty
```

### Examples

```bash
str1="hello"
str2="world"

if [ "$str1" = "$str2" ]; then
    echo "Strings are equal"
fi

if [ "$str1" != "$str2" ]; then
    echo "Strings are different"
fi

if [ -z "$str1" ]; then
    echo "String is empty"
fi

if [ -n "$str1" ]; then
    echo "String is not empty"
fi
```

### Arithmetic Comparison (Double Parentheses)

```bash
((a > b))        # Greater than
((a < b))        # Less than
((a == b))       # Equal
((a != b))       # Not equal
((a >= b))       # Greater than or equal
((a <= b))       # Less than or equal
```

### Examples

```bash
a=10
b=5

if ((a > b)); then
    echo "a is greater than b"
fi

if ((a == 10)); then
    echo "a equals 10"
fi
```

---

## File Test Operators

### File Existence and Type

```bash
-e file      # File exists
-f file      # File exists and is a regular file
-d file      # File exists and is a directory
-h file      # File exists and is a symbolic link
-L file      # Same as -h
-b file      # File exists and is a block special file
-c file      # File exists and is a character special file
-S file      # File exists and is a socket
-p file      # File exists and is a named pipe
```

### File Permissions

```bash
-r file      # File exists and is readable
-w file      # File exists and is writable
-x file      # File exists and is executable
-g file      # File exists and has set-group-id flag set
-u file      # File exists and has set-user-id flag set
-k file      # File exists and has sticky bit set
```

### File Comparison

```bash
file1 -nt file2    # file1 is newer than file2
file1 -ot file2    # file1 is older than file2
file1 -ef file2    # file1 and file2 have the same device and inode numbers
```

### File Content

```bash
-s file      # File exists and has size greater than zero
```

### Examples

```bash
file="test.txt"

# Check if file exists
if [ -f "$file" ]; then
    echo "File exists"
fi

# Check if directory exists
if [ -d "/tmp" ]; then
    echo "Directory exists"
fi

# Check if file is readable
if [ -r "$file" ]; then
    echo "File is readable"
fi

# Check if file is executable
if [ -x "$file" ]; then
    echo "File is executable"
fi

# Check if file is empty
if [ -s "$file" ]; then
    echo "File is not empty"
else
    echo "File is empty"
fi
```

---

## Case Statements

### Basic Case Statement

```bash
case expression in
    pattern1)
        # code for pattern1
        ;;
    pattern2)
        # code for pattern2
        ;;
    *)
        # default code
        ;;
esac
```

### Pattern Matching

```bash
# Exact match
case $input in
    "yes")
        echo "You said yes"
        ;;
    "no")
        echo "You said no"
        ;;
esac

# Multiple patterns
case $input in
    y|Y|yes|YES)
        echo "Affirmative"
        ;;
    n|N|no|NO)
        echo "Negative"
        ;;
esac

# Wildcard patterns
case $filename in
    *.txt)
        echo "Text file"
        ;;
    *.jpg|*.png)
        echo "Image file"
        ;;
    *)
        echo "Other file"
        ;;
esac

# Character classes
case $char in
    [a-z])
        echo "Lowercase letter"
        ;;
    [A-Z])
        echo "Uppercase letter"
        ;;
    [0-9])
        echo "Digit"
        ;;
    *)
        echo "Other character"
        ;;
esac
```

### Case with Fallthrough

```bash
case $input in
    start|begin)
        echo "Starting..."
        # falls through to next pattern
        ;&
    run|execute)
        echo "Running..."
        ;;
    stop|end)
        echo "Stopping..."
        ;;
esac
```

---

## Logical Operators

### AND (&&)

```bash
# Both conditions must be true
if [ condition1 ] && [ condition2 ]; then
    echo "Both true"
fi

# Using double brackets
if [[ condition1 && condition2 ]]; then
    echo "Both true"
fi

# Short-circuit evaluation
command1 && command2    # Run command2 only if command1 succeeds
```

### OR (||)

```bash
# At least one condition must be true
if [ condition1 ] || [ condition2 ]; then
    echo "At least one true"
fi

# Using double brackets
if [[ condition1 || condition2 ]]; then
    echo "At least one true"
fi

# Short-circuit evaluation
command1 || command2    # Run command2 only if command1 fails
```

### NOT (!)

```bash
# Negate condition
if ! [ condition ]; then
    echo "Condition is false"
fi

# Using double brackets
if [[ ! condition ]]; then
    echo "Condition is false"
fi
```

### Examples

```bash
# Check if file exists AND is readable
if [ -f file.txt ] && [ -r file.txt ]; then
    echo "File exists and is readable"
fi

# Check if number is in range
num=15
if [ $num -ge 10 ] && [ $num -le 20 ]; then
    echo "Number is between 10 and 20"
fi

# Check if string is not empty
if [ -n "$str" ] && [ "$str" != "default" ]; then
    echo "String is valid"
fi

# Check if command succeeds OR use default
command || echo "Command failed, using default"
```

---

## Conditional Patterns

### Testing Variables

```bash
# Test if variable is set
if [ -z "${VAR+x}" ]; then
    echo "VAR is unset"
else
    echo "VAR is set"
fi

# Test if variable is empty
if [ -z "$VAR" ]; then
    echo "VAR is empty"
fi
```

### Testing Exit Status

```bash
# Test command exit status
if command; then
    echo "Command succeeded (exit code 0)"
else
    echo "Command failed (exit code $?)"
fi

# Test specific exit code
if [ $? -eq 0 ]; then
    echo "Success"
fi
```

### Testing String Patterns

```bash
# Test if string contains substring
if [[ "$str" == *"substring"* ]]; then
    echo "Contains substring"
fi

# Test if string starts with pattern
if [[ "$str" == "prefix"* ]]; then
    echo "Starts with prefix"
fi

# Test if string ends with pattern
if [[ "$str" == *"suffix" ]]; then
    echo "Ends with suffix"
fi

# Regex matching
if [[ "$str" =~ ^[0-9]+$ ]]; then
    echo "String is all digits"
fi
```

### Testing Arrays

```bash
# Test if array is empty
if [ ${#array[@]} -eq 0 ]; then
    echo "Array is empty"
fi

# Test if element exists in array
if [[ " ${array[@]} " =~ " element " ]]; then
    echo "Element exists in array"
fi
```

---

## Test Commands

### test Command

```bash
# Equivalent to [ ]
if test condition; then
    echo "True"
fi

# Same as
if [ condition ]; then
    echo "True"
fi
```

### Double Brackets [[ ]]

```bash
# More powerful than single brackets
# Supports pattern matching and logical operators
if [[ $str == "pattern" ]]; then
    echo "Match"
fi

# Supports regex
if [[ $str =~ regex ]]; then
    echo "Match"
fi
```

### Arithmetic Test (( ))

```bash
# For arithmetic comparisons
if (( a > b )); then
    echo "a is greater"
fi
```

---

## Summary of Key Concepts

1. **If Statement**: `if condition; then ... fi`
2. **If-Else**: `if condition; then ... else ... fi`
3. **If-Elif-Else**: Multiple conditions
4. **Numeric Operators**: `-eq`, `-ne`, `-gt`, `-ge`, `-lt`, `-le`
5. **String Operators**: `=`, `!=`, `-z`, `-n`
6. **File Operators**: `-f`, `-d`, `-r`, `-w`, `-x`, `-e`
7. **Case Statement**: Pattern matching with `case ... esac`
8. **Logical Operators**: `&&` (AND), `||` (OR), `!` (NOT)
9. **Double Brackets**: `[[ ]]` for advanced pattern matching
10. **Arithmetic Test**: `(( ))` for numeric comparisons
