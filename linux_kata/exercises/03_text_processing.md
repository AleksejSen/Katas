# Linux Kata: Text Processing and Piping

**Topics:** Pipes, redirection, text processing tools (cat, head, tail, wc, sort, uniq)

---

## Exercise 1: Basic Piping

**Problem:**
1. List all files in /etc and pipe to head to see first 10 lines
2. List all files in /etc and pipe to tail to see last 10 lines
3. List all files in /etc and count the total number of lines
4. List all files in /etc and sort them alphabetically
5. List all files in /etc and sort them in reverse order

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 2: Word and Line Counting

**Problem:**
1. Count the number of lines in /etc/passwd
2. Count the number of words in /etc/passwd
3. Count the number of characters in /etc/passwd
4. Count lines, words, and characters all at once
5. Count the number of files in /etc

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 3: Head and Tail

**Problem:**
1. Display the first 5 lines of /etc/passwd
2. Display the last 5 lines of /etc/passwd
3. Display lines 10-20 of /etc/passwd
4. Display all lines except the first 5 of /etc/passwd
5. Display all lines except the last 5 of /etc/passwd

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 4: Sorting

**Problem:**
1. Sort the /etc/passwd file alphabetically
2. Sort /etc/passwd by the third field (UID) numerically
3. Sort /etc/passwd in reverse order by UID
4. Sort a list of numbers: 5, 2, 8, 1, 9
5. Sort a list of names: Charlie, Alice, Bob, David

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 5: Unique Lines

**Problem:**
1. Create a file with duplicate lines
2. Remove adjacent duplicate lines
3. Count occurrences of each line
4. Show only duplicate lines
5. Show only unique lines

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 6: Cut Command

**Problem:**
1. Extract the first field from /etc/passwd (usernames)
2. Extract the first and third fields from /etc/passwd
3. Extract characters 1-5 from each line of a file
4. Extract specific characters (1, 3, 5) from each line
5. Extract the second field from a comma-separated file

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 7: Combining Tools

**Problem:**
1. List all files in /etc, sort them, and show first 10
2. Extract usernames from /etc/passwd, sort them, and show unique
3. Count the number of users in /etc/passwd
4. Find the largest UID in /etc/passwd
5. Find the smallest UID in /etc/passwd

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 8: Redirection

**Problem:**
1. List files in /etc and save to a file called etc_files.txt
2. Append the output of ls -l to etc_files.txt
3. Save the first 10 lines of /etc/passwd to first10.txt
4. Save the last 10 lines of /etc/passwd to last10.txt
5. Redirect errors to a file when listing a non-existent directory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 9: Tee Command

**Problem:**
1. List files and save to file while also displaying on screen
2. Count lines, save to file, and display on screen
3. Sort a file, save to new file, and display
4. Create a log of commands while executing them
5. Combine multiple commands and save all output

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 10: Complex Pipelines

**Problem:**
1. Find the 5 largest files in /var/log
2. Count the number of unique users in /etc/passwd
3. Find the user with the highest UID in /etc/passwd
4. Sort /etc/passwd by home directory path
5. Count how many users have /bin/bash as shell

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
ls /etc | head
ls /etc | tail
ls /etc | wc -l
ls /etc | sort
ls /etc | sort -r
```

### Solution 2
```bash
wc -l /etc/passwd
wc -w /etc/passwd
wc -c /etc/passwd
wc /etc/passwd
ls /etc | wc -l
```

### Solution 3
```bash
head -n 5 /etc/passwd
tail -n 5 /etc/passwd
head -n 20 /etc/passwd | tail -n 11
tail -n +6 /etc/passwd
head -n -5 /etc/passwd
```

### Solution 4
```bash
sort /etc/passwd
sort -t: -k3 -n /etc/passwd
sort -t: -k3 -nr /etc/passwd
echo -e "5\n2\n8\n1\n9" | sort -n
echo -e "Charlie\nAlice\nBob\nDavid" | sort
```

### Solution 5
```bash
echo -e "apple\nbanana\napple\ncherry\nbanana" > duplicates.txt
uniq duplicates.txt
uniq -c duplicates.txt
uniq -d duplicates.txt
uniq -u duplicates.txt
```

### Solution 6
```bash
cut -d: -f1 /etc/passwd
cut -d: -f1,3 /etc/passwd
cut -c1-5 file.txt
cut -c1,3,5 file.txt
cut -d, -f2 file.csv
```

### Solution 7
```bash
ls /etc | sort | head
cut -d: -f1 /etc/passwd | sort | uniq
wc -l /etc/passwd
cut -d: -f3 /etc/passwd | sort -n | tail -1
cut -d: -f3 /etc/passwd | sort -n | head -1
```

### Solution 8
```bash
ls /etc > etc_files.txt
ls -l >> etc_files.txt
head -n 10 /etc/passwd > first10.txt
tail -n 10 /etc/passwd > last10.txt
ls /nonexistent 2> error.txt
```

### Solution 9
```bash
ls | tee files.txt
wc -l /etc/passwd | tee count.txt
sort file.txt | tee sorted.txt
ls | tee -a log.txt
```

### Solution 10
```bash
du -h /var/log/* | sort -hr | head -5
cut -d: -f1 /etc/passwd | sort | uniq | wc -l
sort -t: -k3 -n /etc/passwd | tail -1
sort -t: -k6 /etc/passwd
grep "/bin/bash" /etc/passwd | wc -l
```

</details>
