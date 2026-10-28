# Loops Reference

This reference covers bash looping constructs including for loops, while loops, and loop control statements.

## Table of Contents

1. [For Loops](#for-loops)
2. [While Loops](#while-loops)
3. [Until Loops](#until-loops)
4. [Loop Control](#loop-control)
5. [Loop Patterns](#loop-patterns)

---

## For Loops

### Basic For Loop with Range

```bash
# Iterate over a range of numbers
for i in {1..10}; do
    echo $i
done

# Range with step
for i in {0..20..2}; do
    echo $i                  # 0, 2, 4, ..., 20
done
```

### For Loop with List

```bash
# Iterate over explicit list
for name in Alice Bob Charlie; do
    echo "Hello, $name"
done

# Iterate over command output
for file in $(ls); do
    echo "File: $file"
done
```

### For Loop with Files

```bash
# Iterate over all .txt files
for file in *.txt; do
    echo "Processing: $file"
done

# Iterate over files with pattern
for log in log*.txt; do
    echo "Log: $log"
done
```

### For Loop with Array

```bash
# Iterate over array elements
colors=("red" "green" "blue" "yellow")
for color in "${colors[@]}"; do
    echo "Color: $color"
done

# Iterate with index
for i in "${!colors[@]}"; do
    echo "Index $i: ${colors[$i]}"
done
```

### C-Style For Loop

```bash
# C-style syntax
for ((i=0; i<10; i++)); do
    echo $i
done

# Multiple variables
for ((i=0, j=10; i<j; i++, j--)); do
    echo "i=$i, j=$j"
done

# Step size
for ((i=0; i<=20; i+=5)); do
    echo $i                  # 0, 5, 10, 15, 20
done
```

---

## While Loops

### Basic While Loop

```bash
# While condition is true
count=10
while [ $count -gt 0 ]; do
    echo $count
    ((count--))
done
```

### While Loop Reading File

```bash
# Read file line by line
while IFS= read -r line; do
    echo "Line: $line"
done < file.txt

# With line numbers
line_num=1
while IFS= read -r line; do
    echo "$line_num: $line"
    ((line_num++))
done < file.txt
```

### While Loop with Command

```bash
# While command succeeds
while ping -c 1 example.com > /dev/null 2>&1; do
    echo "Server is up"
    sleep 5
done
echo "Server is down"
```

### Infinite While Loop

```bash
# Run forever (use break or Ctrl+C to exit)
while true; do
    echo "Running..."
    sleep 1
done

# Or using :
while :; do
    echo "Running..."
    sleep 1
done
```

---

## Until Loops

### Basic Until Loop

```bash
# Run until condition becomes true
count=1
until [ $count -gt 5 ]; do
    echo $count
    ((count++))
done
```

### Until Loop with Condition

```bash
# Wait for file to exist
until [ -f /tmp/ready ]; do
    echo "Waiting for file..."
    sleep 1
done
echo "File exists!"
```

---

## Loop Control

### break - Exit Loop

```bash
# Exit loop when condition met
for i in {1..20}; do
    if [ $i -eq 10 ]; then
        break                # Exit loop
    fi
    echo $i
done
```

### continue - Skip Iteration

```bash
# Skip even numbers
for i in {1..10}; do
    if [ $((i % 2)) -eq 0 ]; then
        continue             # Skip to next iteration
    fi
    echo $i                  # Only odd numbers
done
```

### break and continue with Levels

```bash
# break with level (nested loops)
for i in {1..3}; do
    for j in {1..3}; do
        if [ $i -eq 2 ] && [ $j -eq 2 ]; then
            break 2          # Break out of both loops
        fi
        echo "$i, $j"
    done
done

# continue with level
for i in {1..3}; do
    for j in {1..3}; do
        if [ $j -eq 2 ]; then
            continue 2       # Skip to next iteration of outer loop
        fi
        echo "$i, $j"
    done
done
```

---

## Loop Patterns

### Nested Loops

```bash
# Multiplication table
for i in {1..5}; do
    for j in {1..5}; do
        echo -n "$((i * j))\t"
    done
    echo                    # New line
done
```

### Loop with Exit Status

```bash
# Continue while command succeeds
while command; do
    echo "Command succeeded"
    # do something
done

# Exit on failure
while true; do
    if ! some_command; then
        break
    fi
    sleep 1
done
```

### Loop with Counter

```bash
# Simple counter
for ((i=1; i<=10; i++)); do
    echo $i
done

# While counter
count=0
while [ $count -lt 10 ]; do
    echo $count
    ((count++))
done
```

### Loop with Arrays

```bash
# Iterate over array
fruits=("apple" "banana" "cherry")
for fruit in "${fruits[@]}"; do
    echo "I like $fruit"
done

# Iterate with index
for i in "${!fruits[@]}"; do
    echo "Index $i: ${fruits[$i]}"
done
```

### Loop over Command Output

```bash
# Loop over file list
for file in $(find . -name "*.txt"); do
    echo "Found: $file"
done

# Loop over lines (using process substitution)
while IFS= read -r line; do
    echo "Line: $line"
done < <(command)
```

---

## Common Loop Use Cases

### Processing Files

```bash
# Process all files in directory
for file in /path/to/files/*; do
    echo "Processing $file"
    # Process file
done
```

### Reading Configuration

```bash
# Read key=value pairs
while IFS='=' read -r key value; do
    echo "Key: $key, Value: $value"
done < config.txt
```

### Batch Processing

```bash
# Process items in batches
batch_size=5
current=0
for item in "${items[@]}"; do
    # Process item
    ((current++))
    if [ $((current % batch_size)) -eq 0 ]; then
        echo "Processed batch"
    fi
done
```

### Countdown Timer

```bash
# Countdown
seconds=10
while [ $seconds -gt 0 ]; do
    echo "Time remaining: $seconds"
    sleep 1
    ((seconds--))
done
echo "Time's up!"
```

---

## Summary of Key Concepts

1. **For Loop**: `for item in list; do ... done`
2. **Range**: `{start..end}` or `{start..end..step}`
3. **While Loop**: `while condition; do ... done`
4. **Until Loop**: `until condition; do ... done`
5. **break**: Exit loop
6. **continue**: Skip to next iteration
7. **C-style**: `for ((init; condition; increment))`
8. **Reading Files**: `while IFS= read -r line; do ... done < file`
9. **Arrays**: `for item in "${array[@]}"`
10. **Nested Loops**: Loops inside loops for multi-dimensional iteration
