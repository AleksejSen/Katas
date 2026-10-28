# Linux Kata: Navigation

**Topics:** Directory navigation, file listing, path understanding

---

## Exercise 1: Basic Navigation

**Problem:**
1. Print your current working directory
2. Navigate to your home directory
3. Navigate to the root directory
4. Navigate back to your home directory
5. Navigate to the previous directory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 2: Listing Files

**Problem:**
1. List all files in the current directory
2. List files in long format showing permissions
3. List all files including hidden files
4. List files with human-readable sizes
5. List files sorted by modification time (newest first)

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 3: Understanding Paths

**Problem:**
1. Show the absolute path of your current directory
2. Show the absolute path of your home directory
3. Navigate to /tmp and show the absolute path
4. Return to your home directory using ~
5. Navigate to /etc and then back to previous directory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 4: Directory Exploration

**Problem:**
1. Navigate to /etc
2. List only directories in /etc
3. Count the number of directories in /etc
4. Navigate to /usr
5. List the first 10 files in /usr

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 5: Relative vs Absolute Paths

**Problem:**
1. From your home directory, navigate to /tmp using absolute path
2. From /tmp, navigate to /var/log using absolute path
3. From /var/log, navigate to /var using relative path
4. From /var, navigate to /tmp using relative path
5. Return to home directory using the previous directory command

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 6: Combining Navigation and Listing

**Problem:**
1. Navigate to /etc and list files showing permissions
2. Navigate to /var and list files sorted by size
3. Navigate to /tmp and list all files including hidden
4. Navigate to /usr/bin and count the number of files
5. Return to home directory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 7: Advanced Listing

**Problem:**
1. List files in /etc with detailed information and color
2. List files in reverse order by modification time
3. List files recursively in your home directory (show only first 20 lines)
4. List only files (not directories) in current directory
5. List files with their inode numbers

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 8: Path Manipulation

**Problem:**
1. Create a directory structure: ~/test/dir1/dir2
2. Navigate to dir2 using relative paths
3. Go back to test directory using ../
4. Navigate to dir2 using absolute path
5. Clean up by removing the test directory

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
pwd
cd
cd /
cd ~
cd -
```

### Solution 2
```bash
ls
ls -l
ls -a
ls -lh
ls -lt
```

### Solution 3
```bash
pwd
echo $HOME
cd /tmp
pwd
cd ~
cd /etc
cd -
```

### Solution 4
```bash
cd /etc
ls -d */
ls -d */ | wc -l
cd /usr
ls | head -10
```

### Solution 5
```bash
cd ~
cd /tmp
cd /var/log
cd ..
cd ../tmp
cd -
```

### Solution 6
```bash
cd /etc
ls -l
cd /var
ls -lS
cd /tmp
ls -a
cd /usr/bin
ls | wc -l
cd ~
```

### Solution 7
```bash
ls -lh --color=auto /etc
ls -ltr /etc
ls -R ~ | head -20
ls -p | grep -v /
ls -i
```

### Solution 8
```bash
mkdir -p ~/test/dir1/dir2
cd ~/test/dir1/dir2
cd ../../
cd ~/test/dir1/dir2
cd ~
rm -rf test
```

</details>
