# Linux Kata: Archives and Compression

**Topics:** tar, gzip, gunzip, zip, unzip - Creating and extracting archives

---

## Exercise 1: Basic tar Operations

**Problem:**
1. Create a directory with some files
2. Create a tar archive of the directory
3. List the contents of the tar archive
4. Extract the tar archive to a new location
5. Verify the extraction worked

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 2: tar with gzip Compression

**Problem:**
1. Create a tar archive with gzip compression (.tar.gz)
2. Compare the size of the compressed vs uncompressed archive
3. List the contents of the .tar.gz file
4. Extract the .tar.gz file
5. Clean up all archives

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 3: tar with bzip2 Compression

**Problem:**
1. Create a tar archive with bzip2 compression (.tar.bz2)
2. Compare the size with gzip compression
3. List the contents of the .tar.bz2 file
4. Extract the .tar.bz2 file
5. Compare extraction times

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 4: Extracting Specific Files

**Problem:**
1. Create a tar archive with multiple files
2. List the archive contents
3. Extract only a specific file from the archive
4. Extract files matching a pattern from the archive
5. Extract to a specific directory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 5: gzip Operations

**Problem:**
1. Create a large text file
2. Compress it with gzip
3. Check the original vs compressed size
4. Decompress the file
5. Compress and keep original file

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 6: zip Operations

**Problem:**
1. Create several files
2. Create a zip archive of the files
3. List the contents of the zip file
4. Extract the zip file
5. Create a zip archive of a directory recursively

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 7: unzip Operations

**Problem:**
1. Create a zip archive with nested directories
2. List the contents of the zip file
3. Extract the zip file to a specific directory
4. Extract only specific files from the zip
5. Test the integrity of the zip file

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 8: Comparing Compression Methods

**Problem:**
1. Create a test directory with various file types
2. Create archives using: tar, tar.gz, tar.bz2, zip
3. Compare the sizes of all archives
4. Time the compression for each method
5. Note which is fastest and which compresses best

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 9: Updating Archives

**Problem:**
1. Create a tar archive
2. Add a new file to the existing tar archive
3. Update a file in the tar archive
4. Remove a file from the tar archive
5. Verify the changes

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 10: Practical Archive Tasks

**Problem:**
1. Create a backup of your home directory (exclude hidden files)
2. Create a compressed backup of /etc directory
3. Extract a specific configuration file from the backup
4. Create a zip archive of log files older than 7 days
5. Verify archive integrity before extraction

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 11: Streaming Archives

**Problem:**
1. Create a tar archive and pipe it through gzip in one command
2. Extract a tar.gz archive by piping through gunzip
3. Create a tar archive over SSH
4. Extract a tar archive received over SSH
5. Compress and send a directory to another location

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 12: Archive Verification

**Problem:**
1. Create a tar archive
2. Verify the archive integrity
3. Create a corrupted archive and test
4. Use different verbosity levels with tar
5. Check if files in archive match source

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
mkdir -p testdir
echo "file1" > testdir/file1.txt
echo "file2" > testdir/file2.txt
tar -cvf archive.tar testdir/
tar -tvf archive.tar
tar -xvf archive.tar -C extracted/
ls extracted/
```

### Solution 2
```bash
tar -cvf archive.tar testdir/
tar -czvf archive.tar.gz testdir/
ls -lh archive.tar archive.tar.gz
tar -tzvf archive.tar.gz
tar -xzvf archive.tar.gz
rm archive.tar archive.tar.gz
```

### Solution 3
```bash
tar -cjvf archive.tar.bz2 testdir/
ls -lh archive.tar.gz archive.tar.bz2
tar -tjvf archive.tar.bz2
tar -xjvf archive.tar.bz2
```

### Solution 4
```bash
mkdir -p testdir
echo "file1" > testdir/file1.txt
echo "file2" > testdir/file2.txt
echo "file3" > testdir/file3.txt
tar -cvf archive.tar testdir/
tar -tvf archive.tar
tar -xvf archive.tar testdir/file1.txt
tar -xvf archive.tar --wildcards "testdir/file*.txt"
tar -xvf archive.tar -C newlocation/
```

### Solution 5
```bash
dd if=/dev/zero of=largefile.txt bs=1M count=10
gzip largefile.txt
ls -lh largefile.txt largefile.txt.gz
gunzip largefile.txt.gz
gzip -k largefile.txt
```

### Solution 6
```bash
mkdir -p testdir
echo "file1" > testdir/file1.txt
echo "file2" > testdir/file2.txt
zip archive.zip testdir/file1.txt testdir/file2.txt
unzip -l archive.zip
unzip archive.zip
zip -r archive_dir.zip testdir/
```

### Solution 7
```bash
mkdir -p testdir/subdir
echo "file1" > testdir/file1.txt
echo "file2" > testdir/subdir/file2.txt
zip -r archive.zip testdir/
unzip -l archive.zip
unzip archive.zip -d extracted/
unzip archive.zip testdir/file1.txt
unzip -t archive.zip
```

### Solution 8
```bash
mkdir -p testdir
echo "text" > testdir/text.txt
dd if=/dev/zero of=testdir/binary.bin bs=1M count=1
time tar -cvf archive.tar testdir/
time tar -czvf archive.tar.gz testdir/
time tar -cjvf archive.tar.bz2 testdir/
time zip -r archive.zip testdir/
ls -lh archive.*
```

### Solution 9
```bash
mkdir -p testdir
echo "file1" > testdir/file1.txt
tar -cvf archive.tar testdir/
echo "file2" > testdir/file2.txt
tar -rvf archive.tar testdir/file2.txt
echo "updated" > testdir/file1.txt
tar -uvf archive.tar testdir/file1.txt
tar --delete -f archive.tar testdir/file2.txt
tar -tvf archive.tar
```

### Solution 10
```bash
tar -cvf home_backup.tar ~/*
tar -czvf etc_backup.tar.gz /etc
tar -xzvf etc_backup.tar.gz etc/passwd
find /var/log -name "*.log" -mtime +7 | zip old_logs.zip -@
tar -tzvf archive.tar.gz
```

### Solution 11
```bash
tar -cvf - testdir/ | gzip > archive.tar.gz
gunzip -c archive.tar.gz | tar -xvf -
tar -cvf - testdir/ | ssh user@host "tar -xvf -"
ssh user@host "tar -cvf - testdir/" | tar -xvf -
tar -czf - testdir/ | ssh user@host "cat > remote_archive.tar.gz"
```

### Solution 12
```bash
tar -cvf archive.tar testdir/
tar -tvf archive.tar
tar -Wvf archive.tar  # Verify
dd if=/dev/zero of=corrupt.tar bs=1 count=1
tar -tvf corrupt.tar  # Will show errors
tar -cvf archive.tar testdir/
tar -cvvf archive.tar testdir/  # More verbose
```

</details>
