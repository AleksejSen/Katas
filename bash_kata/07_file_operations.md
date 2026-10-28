# Bash Kata: File Operations

**Topics:** File I/O, redirection, pipes

---

## Exercise 1: Reading file content

**Problem:** Create a file called `data.txt` with 3 lines of text. Read and print the entire file content.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: Writing to files

**Problem:** Write the string "Hello, File!" to a file called `output.txt`. Append the string "This is appended." to the same file. Print the file content.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: Reading file line by line

**Problem:** Create a file with 5 lines of text. Read it line by line and print each line with a line number prefix.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Standard output redirection

**Problem:** Run the `ls` command and redirect its output to `files.txt`. Print the content of files.txt.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Standard error redirection

**Problem:** Try to list a non-existent directory and redirect the error to `error.txt`. Print the content of error.txt.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Piping commands

**Problem:** List all files in the current directory, pipe to grep to find only .txt files, then pipe to wc to count them.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: Here document

**Problem:** Use a here document to create a file called `config.txt` with:
- key1=value1
- key2=value2
- key3=value3

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: Here string

**Problem:** Use a here string to pass a string to `wc -w` to count words. Test with the string "Hello World Bash Scripting".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 9: File descriptors

**Problem:** Open a file descriptor for reading, read from it, then close it. Use file descriptor 3.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 10: Process substitution

**Problem:** Use process substitution to compare the output of two commands. Compare `ls` output of current directory with `/tmp` directory.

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
echo -e "Line 1\nLine 2\nLine 3" > data.txt
cat data.txt
```

### Solution 2
```bash
echo "Hello, File!" > output.txt
echo "This is appended." >> output.txt
cat output.txt
```

### Solution 3
```bash
echo -e "Line 1\nLine 2\nLine 3\nLine 4\nLine 5" > lines.txt
line_num=1
while IFS= read -r line; do
    echo "$line_num: $line"
    ((line_num++))
done < lines.txt
```

### Solution 4
```bash
ls > files.txt
cat files.txt
```

### Solution 5
```bash
ls /nonexistent 2> error.txt
cat error.txt
```

### Solution 6
```bash
ls | grep "\.txt$" | wc -l
```

### Solution 7
```bash
cat > config.txt << EOF
key1=value1
key2=value2
key3=value3
EOF
cat config.txt
```

### Solution 8
```bash
wc -w <<< "Hello World Bash Scripting"
```

### Solution 9
```bash
exec 3< data.txt
read -u 3 line
echo "Read: $line"
exec 3<&-
```

### Solution 10
```bash
diff <(ls) <(ls /tmp)
```

</details>
