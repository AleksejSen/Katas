# Linux Kata: Grep, Sed, and Awk

**Topics:** Pattern matching with grep, text transformation with sed, data processing with awk

---

## Exercise 1: Basic Grep

**Problem:**
1. Search for the word "root" in /etc/passwd
2. Search for "bash" in /etc/passwd (case insensitive)
3. Count how many lines contain "nologin" in /etc/passwd
4. Find all lines that DON'T contain "bash" in /etc/passwd
5. Show line numbers when searching for "mail" in /etc/passwd

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 2: Grep Patterns

**Problem:**
1. Find all lines starting with "root" in /etc/passwd
2. Find all lines ending with "bash" in /etc/passwd
3. Find lines containing numbers in /etc/passwd
4. Find lines with exactly 7 colon-separated fields in /etc/passwd
5. Find lines containing the pattern "bin" repeated

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 3: Grep Recursive and Files

**Problem:**
1. Search for "error" recursively in /var/log
2. Find all .conf files in /etc containing "hostname"
3. Search for "TODO" in all files in current directory
4. Find files in /etc that contain "ssh"
5. Count files containing "config" in /etc

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 4: Basic Sed

**Problem:**
1. Replace "root" with "admin" in /etc/passwd (display only)
2. Replace all occurrences of "bash" with "sh" in /etc/passwd
3. Delete lines containing "nologin" from /etc/passwd
4. Delete the first 5 lines of /etc/passwd
5. Delete blank lines from a file

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 5: Sed Substitution

**Problem:**
1. Replace "old" with "new" only on lines 5-10
2. Replace only the second occurrence of "bash" on each line
3. Remove all numbers from a file
4. Convert all lowercase letters to uppercase
5. Replace multiple spaces with single space

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 6: Sed with Files

**Problem:**
1. Edit a file in place to replace "foo" with "bar"
2. Make a backup before editing in place
3. Insert a line at the beginning of a file
4. Append a line at the end of a file
5. Delete lines matching a pattern in place

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 7: Basic Awk

**Problem:**
1. Print the first field of /etc/passwd
2. Print the first and third fields of /etc/passwd
3. Print the last field of /etc/passwd
4. Print all fields of /etc/passwd
5. Print the number of fields on each line of /etc/passwd

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 8: Awk Filtering

**Problem:**
1. Print lines where the third field (UID) is greater than 1000
2. Print lines where the last field is "/bin/bash"
3. Print lines where the first field starts with "r"
4. Print lines with more than 6 fields
5. Print lines where field 3 is between 100 and 200

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 9: Awk Calculations

**Problem:**
1. Calculate the sum of the third field (UID) in /etc/passwd
2. Calculate the average of the third field
3. Count the number of lines in /etc/passwd
4. Find the maximum UID in /etc/passwd
5. Find the minimum UID in /etc/passwd

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 10: Awk Formatting

**Problem:**
1. Print usernames and UIDs in format: "user: uid"
2. Print with column headers
3. Align output in columns
4. Add line numbers to output
5. Format output with custom separator

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 11: Combining Grep, Sed, Awk

**Problem:**
1. Find lines with "bash", extract username, sort them
2. Search for "error", extract timestamp, count occurrences
3. Find lines with "root", replace with "admin", save to file
4. Extract usernames, convert to uppercase, sort unique
5. Count unique shells in /etc/passwd

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 12: Complex Text Processing

**Problem:**
1. Parse a CSV file and extract specific columns
2. Process log file to find error patterns
3. Extract IP addresses from a file
4. Transform a configuration file
5. Generate a report from data file

**Your solution:**

```bash
# Write your commands here
```

---

## Solutions

<details>
<summary>Click to reveal solutions</summary>

### Solution 1
```bash
grep "root" /etc/passwd
grep -i "bash" /etc/passwd
grep -c "nologin" /etc/passwd
grep -v "bash" /etc/passwd
grep -n "mail" /etc/passwd
```

### Solution 2
```bash
grep "^root" /etc/passwd
grep "bash$" /etc/passwd
grep "[0-9]" /etc/passwd
awk -F: 'NF==7' /etc/passwd
grep "bin.*bin" /etc/passwd
```

### Solution 3
```bash
grep -r "error" /var/log
grep -r "hostname" /etc/*.conf
grep -r "TODO" .
find /etc -type f -exec grep -l "ssh" {} \;
grep -rl "config" /etc | wc -l
```

### Solution 4
```bash
sed 's/root/admin/' /etc/passwd
sed 's/bash/sh/g' /etc/passwd
sed '/nologin/d' /etc/passwd
sed '1,5d' /etc/passwd
sed '/^$/d' file.txt
```

### Solution 5
```bash
sed '5,10s/old/new/' file.txt
sed 's/bash/sh/2' file.txt
sed 's/[0-9]//g' file.txt
sed 's/[a-z]/\U&/g' file.txt
sed 's/  */ /g' file.txt
```

### Solution 6
```bash
sed -i 's/foo/bar/g' file.txt
sed -i.bak 's/foo/bar/g' file.txt
sed -i '1i\First line' file.txt
sed -i '$a\Last line' file.txt
sed -i '/pattern/d' file.txt
```

### Solution 7
```bash
awk -F: '{print $1}' /etc/passwd
awk -F: '{print $1, $3}' /etc/passwd
awk -F: '{print $NF}' /etc/passwd
awk -F: '{print $0}' /etc/passwd
awk -F: '{print NF}' /etc/passwd
```

### Solution 8
```bash
awk -F: '$3 > 1000' /etc/passwd
awk -F: '$NF == "/bin/bash"' /etc/passwd
awk -F: '$1 ~ /^r/' /etc/passwd
awk -F: 'NF > 6' /etc/passwd
awk -F: '$3 >= 100 && $3 <= 200' /etc/passwd
```

### Solution 9
```bash
awk -F: '{sum += $3} END {print sum}' /etc/passwd
awk -F: '{sum += $3; count++} END {print sum/count}' /etc/passwd
awk 'END {print NR}' /etc/passwd
awk -F: '$3 > max {max = $3} END {print max}' /etc/passwd
awk -F: 'NR==1 || $3 < min {min = $3} END {print min}' /etc/passwd
```

### Solution 10
```bash
awk -F: '{print $1 ": " $3}' /etc/passwd
awk -F: 'BEGIN {print "User\tUID"} {print $1 "\t" $3}' /etc/passwd
awk -F: '{printf "%-15s %10s\n", $1, $3}' /etc/passwd
awk -F: '{print NR ": " $1}' /etc/passwd
awk -F: 'BEGIN {OFS=" | "} {print $1, $3}' /etc/passwd
```

### Solution 11
```bash
grep "bash" /etc/passwd | awk -F: '{print $1}' | sort
grep "error" log.txt | awk '{print $1}' | sort | uniq -c
sed 's/root/admin/g' /etc/passwd > new_passwd.txt
awk -F: '{print $1}' /etc/passwd | tr '[:lower:]' '[:upper:]' | sort -u
awk -F: '{print $NF}' /etc/passwd | sort | uniq -c
```

### Solution 12
```bash
awk -F, '{print $1, $3}' data.csv
grep "ERROR" log.txt | awk '{print $2}' | sort | uniq -c
grep -o '[0-9]\{1,3\}\.[0-9]\{1,3\}\.[0-9]\{1,3\}\.[0-9]\{1,3\}' file.txt
sed 's/key=value/key = value/g' config.txt
awk -F, '{sum+=$2; count++} END {print "Average:", sum/count}' data.csv
```

</details>
