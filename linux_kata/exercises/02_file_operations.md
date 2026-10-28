# Linux Kata: File Operations

**Topics:** Creating, copying, moving, deleting files, file permissions

---

## Exercise 1: Creating Files

**Problem:**
1. Create an empty file called test.txt in your home directory
2. Create three files: file1.txt, file2.txt, file3.txt in one command
3. Create files log1.txt through log5.txt using brace expansion
4. Create a directory called workspace in your home directory
5. Create a file called notes.txt inside workspace

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 2: Copying Files

**Problem:**
1. Copy test.txt to test_copy.txt
2. Copy file1.txt, file2.txt, file3.txt to workspace directory
3. Copy the entire workspace directory to workspace_backup
4. Copy log1.txt to workspace/ with a new name log.txt
5. Verify the copies were created

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 3: Moving and Renaming

**Problem:**
1. Rename test.txt to original.txt
2. Move file1.txt to workspace/
3. Move all log files to workspace/
4. Rename workspace to my_workspace
5. Move my_workspace to /tmp/

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 4: Deleting Files

**Problem:**
1. Delete test_copy.txt
2. Delete all log files in current directory
3. Delete the workspace_backup directory
4. Delete all .txt files in current directory (with confirmation)
5. Delete the /tmp/my_workspace directory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 5: File Permissions

**Problem:**
1. Create a script file called script.sh with content: echo "Hello"
2. Make script.sh executable
3. Check the permissions of script.sh
4. Remove execute permission from script.sh
5. Make script.sh readable, writable, and executable for owner only

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 6: File Content

**Problem:**
1. Create a file called data.txt with the content: "Hello, World!"
2. View the content of data.txt
3. Append "This is appended." to data.txt
4. View the updated content
5. Create a file with multiple lines using echo

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 7: Hard and Symbolic Links

**Problem:**
1. Create a file called original.txt with some content
2. Create a hard link called hardlink.txt to original.txt
3. Create a symbolic link called symlink.txt to original.txt
4. Verify all three files have the same content
5. List the files to see the link indicators

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 8: File Information

**Problem:**
1. Create a file and check its size
2. Check the inode number of the file
3. Check the file type of /etc/passwd
4. Check the file type of /dev/null
5. Check the number of hard links to your file

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 9: Batch Operations

**Problem:**
1. Create 10 files named data1.txt through data10.txt
2. Copy all data files to a directory called backup
3. Rename all backup files to have .bak extension
4. Delete all original data files
5. List the backup directory contents

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 10: Owner and Group

**Problem:**
1. Check the owner and group of a file you created
2. Check the owner and group of /etc/passwd
3. Try to change the owner of a file (may require sudo)
4. Check the permissions of /bin/ls
5. Explain why you can or cannot change the owner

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
touch ~/test.txt
touch file1.txt file2.txt file3.txt
touch log{1..5}.txt
mkdir ~/workspace
touch ~/workspace/notes.txt
```

### Solution 2
```bash
cp test.txt test_copy.txt
cp file1.txt file2.txt file3.txt workspace/
cp -r workspace workspace_backup
cp log1.txt workspace/log.txt
ls workspace/
```

### Solution 3
```bash
mv test.txt original.txt
mv file1.txt workspace/
mv log*.txt workspace/
mv workspace my_workspace
mv my_workspace /tmp/
```

### Solution 4
```bash
rm test_copy.txt
rm log*.txt
rm -r workspace_backup
rm -i *.txt
rm -r /tmp/my_workspace
```

### Solution 5
```bash
echo 'echo "Hello"' > script.sh
chmod +x script.sh
ls -l script.sh
chmod -x script.sh
chmod 700 script.sh
```

### Solution 6
```bash
echo "Hello, World!" > data.txt
cat data.txt
echo "This is appended." >> data.txt
cat data.txt
echo -e "Line1\nLine2\nLine3" > multiline.txt
```

### Solution 7
```bash
echo "Content" > original.txt
ln original.txt hardlink.txt
ln -s original.txt symlink.txt
cat original.txt hardlink.txt symlink.txt
ls -l *.txt
```

### Solution 8
```bash
echo "test" > testfile.txt
ls -lh testfile.txt
ls -i testfile.txt
file /etc/passwd
file /dev/null
ls -l testfile.txt
```

### Solution 9
```bash
touch data{1..10}.txt
mkdir backup
cp data*.txt backup/
cd backup
for f in data*.txt; do mv "$f" "${f%.txt}.bak"; done
cd ..
rm data*.txt
ls backup/
```

### Solution 10
```bash
ls -l testfile.txt
ls -l /etc/passwd
sudo chown root testfile.txt  # May fail depending on permissions
ls -l /bin/ls
# You can only change owner if you're root or have appropriate permissions
```

</details>
