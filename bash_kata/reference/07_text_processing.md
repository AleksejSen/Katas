# Text Processing Reference

This reference covers text processing tools including grep, sed, awk, cut, sort, uniq, and tr.

## Table of Contents

1. [grep](#grep)
2. [sed](#sed)
3. [awk](#awk)
4. [cut](#cut)
5. [sort](#sort)
6. [uniq](#uniq)
7. [tr](#tr)
8. [Combining Tools](#combining-tools)

---

## grep

### Basic grep

```bash
# Search for pattern in file
grep "pattern" file.txt

# Search for pattern in multiple files
grep "pattern" file1.txt file2.txt

# Search recursively in directory
grep -r "pattern" /path/to/dir
```

### Common grep Options

```bash
-i      # Case insensitive
-v      # Invert match (show non-matching lines)
-n      # Show line numbers
-c      # Count matching lines
-l      # Show only filenames
-L      # Show only non-matching filenames
-r      # Recursive search
-E      # Extended regex
-o      # Show only matched part
-w      # Match whole words
```

### Examples

```bash
# Case insensitive search
grep -i "error" log.txt

# Show line numbers
grep -n "pattern" file.txt

# Count matches
grep -c "error" log.txt

# Invert match
grep -v "comment" file.txt

# Whole word match
grep -w "test" file.txt

# Show only matched part
grep -o "[0-9]+" file.txt
```

### Regular Expressions in grep

```bash
# Basic patterns
grep "start.*end" file.txt              # Match "start" followed by "end"
grep "^start" file.txt                  # Lines starting with "start"
grep "end$" file.txt                    # Lines ending with "end"

# Character classes
grep "[0-9]" file.txt                   # Match digits
grep "[a-z]" file.txt                   # Match lowercase
grep "[A-Za-z]" file.txt                # Match letters

# Repetition
grep "a\{3\}" file.txt                  # Exactly 3 'a's
grep "a\{3,5\}" file.txt                # 3 to 5 'a's

# Extended regex (with -E)
grep -E "a{3,5}" file.txt               # 3 to 5 'a's
grep -E "start|end" file.txt           # "start" or "end"
```

### Multiple Patterns

```bash
# OR with -E
grep -E "pattern1|pattern2" file.txt

# Multiple files
grep "pattern" *.txt

# AND (multiple greps)
grep "pattern1" file.txt | grep "pattern2"
```

---

## sed

### Basic sed

```bash
# Print file
sed '' file.txt

# Substitute first occurrence
sed 's/old/new/' file.txt

# Substitute all occurrences
sed 's/old/new/g' file.txt

# Delete lines
sed '3d' file.txt                        # Delete line 3
sed '/pattern/d' file.txt               # Delete lines matching pattern
```

### Substitution

```bash
# Basic substitution
sed 's/foo/bar/' file.txt

# Global substitution
sed 's/foo/bar/g' file.txt

# Delete pattern
sed 's/pattern//g' file.txt

# Case insensitive substitution
sed 's/foo/bar/gI' file.txt

# Replace with newlines
sed 's/,/\n/g' file.txt
```

### Deletion

```bash
# Delete specific line
sed '5d' file.txt

# Delete range
sed '5,10d' file.txt

# Delete pattern
sed '/error/d' file.txt

# Delete from pattern to end
sed '/pattern/,$d' file.txt

# Delete blank lines
sed '/^$/d' file.txt
```

### Printing

```bash
# Print specific line
sed -n '5p' file.txt

# Print range
sed -n '5,10p' file.txt

# Print matching lines
sed -n '/pattern/p' file.txt

# Print non-matching lines
sed -n '/pattern/p' file.txt
```

### Insertion and Append

```bash
# Insert before line
sed '3i\New line' file.txt

# Append after line
sed '3a\New line' file.txt

# Insert before pattern
sed '/pattern/i\Before' file.txt

# Append after pattern
sed '/pattern/a\After' file.txt
```

### Multiple Commands

```bash
# Multiple commands with -e
sed -e 's/foo/bar/' -e 's/baz/qux/' file.txt

# Multiple commands with semicolon
sed 's/foo/bar/; s/baz/qux/' file.txt

# Script file
sed -f script.sed file.txt
```

### In-place Editing

```bash
# Edit file in place (creates backup)
sed -i.bak 's/foo/bar/' file.txt

# Edit in place without backup
sed -i 's/foo/bar/' file.txt
```

---

## awk

### Basic awk

```bash
# Print entire file
awk '{print}' file.txt

# Print specific field
awk '{print $1}' file.txt

# Print multiple fields
awk '{print $1, $3}' file.txt
```

### Field Separators

```bash
# Default (whitespace)
awk '{print $1}' file.txt

# Custom separator
awk -F',' '{print $1}' file.txt

# Multiple separators
awk -F'[:=]' '{print $1}' file.txt
```

### Patterns and Actions

```bash
# Print lines matching pattern
awk '/pattern/ {print}' file.txt

# Print specific field on match
awk '/pattern/ {print $1}' file.txt

# Conditional printing
awk '$3 > 10 {print}' file.txt
```

### Built-in Variables

```bash
$0      # Entire line
$1, $2, # Fields
NF      # Number of fields
NR      # Current record number
FNR     # Record number in current file
FS      # Field separator
OFS     # Output field separator
RS      # Record separator
ORS     # Output record separator
FILENAME # Current filename
```

### Examples

```bash
# Print line number
awk '{print NR, $0}' file.txt

# Print fields with custom separator
awk -F',' '{print $1 " - " $2}' file.txt

# Sum a column
awk '{sum += $1} END {print sum}' numbers.txt

# Average
awk '{sum += $1; count++} END {print sum/count}' numbers.txt

# Count lines
awk 'END {print NR}' file.txt

# Print lines with more than 3 fields
awk 'NF > 3 {print}' file.txt
```

### BEGIN and END Blocks

```bash
# Header and footer
awk 'BEGIN {print "Header"} {print} END {print "Footer"}' file.txt

# Calculate total
awk 'BEGIN {sum=0} {sum += $1} END {print sum}' numbers.txt

# Initialize variables
awk 'BEGIN {FS=","; OFS=" | "} {print $1, $2}' file.txt
```

### Conditional Logic

```bash
# If statement
awk '{if ($1 > 10) print "High"; else print "Low"}' file.txt

# Multiple conditions
awk '$1 > 10 && $2 < 20 {print}' file.txt

# Pattern ranges
awk '/start/,/end/ {print}' file.txt
```

### Arrays in awk

```bash
# Count occurrences
awk '{count[$1]++} END {for (word in count) print word, count[word]}' file.txt

# Sum by key
awk '{sum[$1] += $2} END {for (key in sum) print key, sum[key]}' file.txt
```

---

## cut

### Basic cut

```bash
# Cut by character position
cut -c1-5 file.txt                   # Characters 1-5
cut -c1,3,5 file.txt                 # Characters 1, 3, 5

# Cut by delimiter
cut -d',' -f1 file.txt               # First field (comma-separated)
cut -d':' -f1,3 file.txt             # Fields 1 and 3 (colon-separated)
```

### Common Options

```bash
-d      # Delimiter
-f      # Fields
-c      # Characters
-b      # Bytes
-s      # Suppress lines without delimiter
```

### Examples

```bash
# Extract username from /etc/passwd
cut -d':' -f1 /etc/passwd

# Extract columns from CSV
cut -d',' -f1,3 data.csv

# Extract first 10 characters
cut -c1-10 file.txt

# Extract specific characters
cut -c1,5,10 file.txt
```

---

## sort

### Basic sort

```bash
# Sort lines alphabetically
sort file.txt

# Sort numerically
sort -n numbers.txt

# Sort in reverse
sort -r file.txt
```

### Common Options

```bash
-n      # Numeric sort
-r      # Reverse order
-k      # Sort by specific field
-t      # Field separator
-u      # Unique lines only
-f      # Case insensitive
-b      # Ignore leading blanks
-M      # Month sort
-h      # Human-readable sort (1K, 1M, 1G)
```

### Examples

```bash
# Sort by second field
sort -t',' -k2 file.txt

# Sort numerically by second field
sort -t',' -k2n file.txt

# Sort by multiple fields
sort -t',' -k1,1 -k2n file.txt

# Sort unique lines
sort -u file.txt

# Case insensitive sort
sort -f file.txt

# Sort human-readable sizes
sort -h sizes.txt
```

### Sorting and Uniq

```bash
# Sort and show unique
sort file.txt | uniq

# Count occurrences
sort file.txt | uniq -c

# Show only duplicates
sort file.txt | uniq -d

# Show only non-duplicates
sort file.txt | uniq -u
```

---

## uniq

### Basic uniq

```bash
# Remove adjacent duplicates
uniq file.txt

# Count occurrences
uniq -c file.txt

# Show only duplicates
uniq -d file.txt

# Show only non-duplicates
uniq -u file.txt
```

### Common Options

```bash
-c      # Count occurrences
-d      # Show only duplicates
-u      # Show only non-duplicates
-i      # Case insensitive
-f      # Skip fields
-s      # Skip characters
-w      # Compare only first N characters
```

### Examples

```bash
# Count line occurrences
sort file.txt | uniq -c

# Ignore first field
uniq -f1 file.txt

# Case insensitive
uniq -i file.txt

# Compare first 3 characters
uniq -w3 file.txt
```

---

## tr

### Basic tr

```bash
# Translate characters
tr 'a-z' 'A-Z' < file.txt           # Lowercase to uppercase

# Delete characters
tr -d '0-9' < file.txt              # Remove digits

# Compress characters
tr -s ' ' < file.txt                # Compress spaces
```

### Common Options

```bash
-d      # Delete characters
-s      # Squeeze (compress) repeated characters
-c      # Complement the set
```

### Examples

```bash
# Uppercase
echo "hello" | tr '[:lower:]' '[:upper:]'

# Lowercase
echo "HELLO" | tr '[:upper:]' '[:lower:]'

# Remove digits
echo "abc123def" | tr -d '0-9'

# Remove all non-alphanumeric
echo "hello, world!" | tr -cd '[:alnum:]'

# Replace newlines with spaces
cat file.txt | tr '\n' ' '

# Convert tabs to spaces
expand file.txt | tr '\t' ' '
```

### Character Classes

```bash
[:alnum:]    # Alphanumeric
[:alpha:]    # Alphabetic
[:digit:]    # Digits
[:lower:]    # Lowercase
[:upper:]    # Uppercase
[:space:]    # Whitespace
[:cntrl:]    # Control characters
[:graph:]    # Printable characters (not space)
[:print:]    # Printable characters (including space)
[:punct:]    # Punctuation
```

---

## Combining Tools

### Common Patterns

```bash
# Find and count
grep "error" log.txt | wc -l

# Extract, sort, unique
cut -d',' -f1 file.txt | sort | uniq

# Filter, extract, calculate
grep "pattern" file.txt | awk '{sum += $3} END {print sum}'

# Complex pipeline
cat log.txt | grep "ERROR" | awk '{print $2}' | sort | uniq -c
```

### Real-world Examples

```bash
# Find top 5 words
cat file.txt | tr ' ' '\n' | sort | uniq -c | sort -rn | head -5

# Extract IP addresses from log
grep -o '[0-9]\{1,3\}\.[0-9]\{1,3\}\.[0-9]\{1,3\}\.[0-9]\{1,3\}' log.txt | sort | uniq

# Process CSV data
cut -d',' -f1,3 data.csv | sort -t',' -k2n | head -10

# Find files with specific content
grep -r "TODO" . | cut -d: -f1 | sort | uniq
```

---

## Summary of Key Concepts

1. **grep**: Search for patterns in text
2. **sed**: Stream editor for text transformation
3. **awk**: Pattern scanning and processing language
4. **cut**: Extract specific columns/characters
5. **sort**: Sort lines of text
6. **uniq**: Filter or count adjacent duplicate lines
7. **tr**: Translate or delete characters
8. **Pipelines**: Combine tools with `|` for complex processing
