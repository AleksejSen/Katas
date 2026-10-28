# Bash Kata: Basics

**Topics:** Basic commands, file operations, navigation

---

## Exercise 1: Create a directory structure

**Problem:** Create the following directory structure under `/tmp/bash_kata`:

```
/tmp/bash_kata/
  ├── data/
  ├── logs/
  └── scripts/
```

Then navigate to the scripts directory and print your current working directory.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: File creation and manipulation

**Problem:** Create a file called `test.txt` in the scripts directory with the content "Hello, Bash!". Then copy it to the data directory. Move the original to `logs/`. Finally, list all files in the data directory.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: File permissions and viewing

**Problem:** Make the `test.txt` file in the data directory executable. View the file permissions using `ls -l`. Read the content of the file using `cat`.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Wildcards and pattern matching

**Problem:** In the logs directory, create 5 files: `log1.txt`, `log2.txt`, `log3.txt`, `log4.txt`, `log5.txt`. Then use a wildcard command to list only `log2.txt`, `log3.txt`, and `log4.txt`.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Command chaining

**Problem:** Create a file called `combined.txt` that contains:
- The current date
- Your username
- The number of files in the current directory

All on separate lines, using command chaining in a single command.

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
mkdir -p /tmp/bash_kata/{data,logs,scripts}
cd /tmp/bash_kata/scripts
pwd
```

### Solution 2
```bash
echo "Hello, Bash!" > test.txt
cp test.txt ../data/
mv test.txt ../logs/
ls ../data/
```

### Solution 3
```bash
chmod +x ../data/test.txt
ls -l ../data/test.txt
cat ../data/test.txt
```

### Solution 4
```bash
cd ../logs
touch log{1..5}.txt
ls log[2-4].txt
```

### Solution 5
```bash
echo -e "$(date)\n$(whoami)\n$(ls | wc -l)" > combined.txt
```

</details>
