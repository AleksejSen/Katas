# Bash Kata: Text Processing

**Topics:** grep, sed, awk, text manipulation

---

## Exercise 1: Basic grep

**Problem:** Create a file with multiple lines containing "error" and "warning". Use grep to find all lines containing "error".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: Grep with options

**Problem:** Use grep to:
- Find lines with "error" (case insensitive)
- Show line numbers
- Count matching lines

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: Sed substitution

**Problem:** Create a file with the text "Hello World". Use sed to replace "World" with "Bash".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Sed delete lines

**Problem:** Create a file with 5 lines. Use sed to delete the 3rd line and print the result.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Awk print fields

**Problem:** Create a CSV file with: name,age,city (3 lines). Use awk to print only the name field (first field).

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Awk filtering

**Problem:** Use awk on the CSV file to print only lines where age > 25.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: Awk calculations

**Problem:** Create a file with numbers (one per line). Use awk to calculate and print the sum of all numbers.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: Cut command

**Problem:** Create a file with comma-separated values. Use cut to extract the second field from each line.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 9: Sort command

**Problem:** Create a file with unsorted names (one per line). Sort the names alphabetically and print the result.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 10: Unique command

**Problem:** Create a file with duplicate lines. Use uniq to print only unique lines.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 11: Tr command

**Problem:** Create a string with uppercase letters. Use tr to convert it to lowercase.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 12: Combining tools

**Problem:** Create a log file with timestamps and messages. Use a combination of grep, awk, and sort to:
- Find lines with "ERROR"
- Extract the timestamp
- Sort by timestamp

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
echo -e "error: file not found\nwarning: low memory\nerror: connection failed\ninfo: operation complete" > log.txt
grep "error" log.txt
```

### Solution 2
```bash
grep -i "error" log.txt
grep -n "error" log.txt
grep -c "error" log.txt
```

### Solution 3
```bash
echo "Hello World" > text.txt
sed 's/World/Bash/' text.txt
```

### Solution 4
```bash
echo -e "Line 1\nLine 2\nLine 3\nLine 4\nLine 5" > lines.txt
sed '3d' lines.txt
```

### Solution 5
```bash
echo -e "John,25,NYC\nAlice,30,LA\nBob,20,Chicago" > data.csv
awk -F',' '{print $1}' data.csv
```

### Solution 6
```bash
awk -F',' '$2 > 25 {print $0}' data.csv
```

### Solution 7
```bash
echo -e "10\n20\n30\n40\n50" > numbers.txt
awk '{sum += $1} END {print sum}' numbers.txt
```

### Solution 8
```bash
echo -e "apple,red,fruit\nbanana,yellow,fruit\ncarrot,orange,vegetable" > items.txt
cut -d',' -f2 items.txt
```

### Solution 9
```bash
echo -e "Charlie\nAlice\nBob\nDavid" > names.txt
sort names.txt
```

### Solution 10
```bash
echo -e "apple\nbanana\napple\ncherry\nbanana" > fruits.txt
uniq fruits.txt
```

### Solution 11
```bash
echo "HELLO WORLD" | tr '[:upper:]' '[:lower:]'
```

### Solution 12
```bash
echo -e "2024-01-01 ERROR: failed\n2024-01-02 INFO: success\n2024-01-03 ERROR: timeout" > full_log.txt
grep "ERROR" full_log.txt | awk '{print $1}' | sort
```

</details>
