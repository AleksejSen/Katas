# Essential Linux Commands Reference

This reference covers all essential Linux commands needed for command line proficiency.

## Table of Contents

1. [Navigation](#navigation)
2. [File Operations](#file-operations)
3. [Directory Operations](#directory-operations)
4. [File Permissions](#file-permissions)
5. [Viewing Files](#viewing-files)
6. [File Search](#file-search)
7. [System Information](#system-information)
8. [Process Management](#process-management)
9. [Network Commands](#network-commands)
10. [Text Processing](#text-processing)
11. [Archives and Compression](#archives-and-compression)
12. [Disk Usage](#disk-usage)
13. [User Management](#user-management)
14. [Package Management](#package-management)

---

## Navigation

### pwd - Print Working Directory

Shows the current directory path.

```bash
pwd
# Output: /home/user
```

### cd - Change Directory

Navigate between directories.

```bash
cd                    # Go to home directory
cd ~                  # Go to home directory
cd /                  # Go to root directory
cd ..                 # Go up one directory
cd ../..              # Go up two directories
cd -                  # Go to previous directory
cd /path/to/dir       # Go to specific directory
cd ~/Documents        # Go to Documents in home
```

### ls - List Directory Contents

List files and directories.

```bash
ls                    # List files
ls -l                 # Long format (permissions, owner, size, date)
ls -a                 # List all files including hidden
ls -la                # Long format with hidden files
ls -lh                # Human-readable sizes
ls -lt                # Sort by modification time (newest first)
ls -ltr               # Sort by modification time (oldest first)
ls -R                 # Recursive listing
ls -d */              # List directories only
ls -F                 # Append indicator (/, *, @, =)
ls --color=auto       # Colorize output
```

### ls Output Interpretation

```
-rwxr-xr-- 1 user group 1234 Jan 15 10:30 file.txt
││││││││  │  │    │      │    │    │      │
││││││││  │  │    │      │    │    │      └─ Filename
││││││││  │  │    │      │    │    └──────── Modification time
││││││││  │  │    │      │    └──────────── Size in bytes
││││││││  │  │    │      └───────────────── Group
││││││││  │  │    └──────────────────────── Owner
││││││││  │  └────────────────────────────── Number of hard links
││││││││  └───────────────────────────────── File type (-=file, d=directory, l=symlink)
││││││└───────────────────────────────────── Others permissions
│││││└────────────────────────────────────── Group permissions
│││└─────────────────────────────────────── Owner permissions
││└──────────────────────────────────────── Execute (others)
│└───────────────────────────────────────── Write (others)
└────────────────────────────────────────── Read (others)
```

---

## File Operations

### touch - Create Empty Files

Create new empty files or update timestamps.

```bash
touch file.txt                # Create empty file
touch file1.txt file2.txt     # Create multiple files
touch -c file.txt            # Only update timestamp if file exists
touch -d "2024-01-15" file.txt  # Set specific date
```

### cp - Copy Files/Directories

Copy files and directories.

```bash
cp file.txt copy.txt         # Copy file
cp file.txt /path/to/dir/   # Copy to directory
cp -r dir1/ dir2/            # Copy directory recursively
cp -p file.txt copy.txt      # Preserve attributes
cp -v file.txt copy.txt      # Verbose output
cp -i file.txt copy.txt      # Interactive (prompt before overwrite)
cp -u file.txt copy.txt      # Copy only if source is newer
```

### mv - Move/Rename Files

Move or rename files and directories.

```bash
mv old.txt new.txt           # Rename file
mv file.txt /path/to/dir/    # Move to directory
mv -i file.txt new.txt       # Interactive
mv -v file.txt new.txt       # Verbose
mv -n file.txt new.txt       # Don't overwrite existing
```

### rm - Remove Files/Directories

Delete files and directories.

```bash
rm file.txt                  # Remove file
rm file1.txt file2.txt       # Remove multiple files
rm -r directory/             # Remove directory recursively
rm -f file.txt               # Force remove (no prompt)
rm -i file.txt               # Interactive
rm -rf directory/           # Force recursive removal (use with caution!)
rm -v file.txt               # Verbose
```

### ln - Create Links

Create hard or symbolic links.

```bash
# Hard link (same inode)
ln file.txt hardlink.txt

# Symbolic link (soft link)
ln -s file.txt symlink.txt

# Create link in specific directory
ln -s /path/to/file /path/to/link

# View links
ls -l                        # Shows link target
```

---

## Directory Operations

### mkdir - Make Directories

Create new directories.

```bash
mkdir dirname                # Create directory
mkdir dir1 dir2 dir3         # Create multiple directories
mkdir -p parent/child/grand  # Create nested directories
mkdir -v dirname             # Verbose
mkdir -m 755 dirname         # Set permissions
```

### rmdir - Remove Empty Directories

Remove empty directories.

```bash
rmdir dirname                # Remove empty directory
rmdir -p parent/child        # Remove nested empty directories
rmdir -v dirname             # Verbose
```

---

## File Permissions

### chmod - Change Mode

Modify file permissions.

```bash
# Symbolic mode
chmod +x script.sh           # Add execute permission
chmod -x script.sh           # Remove execute permission
chmod +r file.txt            # Add read permission
chmod +w file.txt            # Add write permission
chmod u+x script.sh          # Add execute for owner
chmod g+r file.txt           # Add read for group
chmod o+w file.txt           # Add write for others
chmod a+r file.txt           # Add read for all

# Numeric mode
chmod 755 script.sh          # rwxr-xr-x
chmod 644 file.txt           # rw-r--r--
chmod 777 file.txt           # rwxrwxrwx
chmod 700 script.sh          # rwx------

# Recursive
chmod -R 755 directory/      # Apply to directory and contents
```

### Permission Numeric Values

```
7 = rwx (4+2+1)  - Read, Write, Execute
6 = rw- (4+2)    - Read, Write
5 = r-x (4+1)    - Read, Execute
4 = r-- (4)      - Read only
0 = --- (0)      - No permissions
```

### chown - Change Owner

Change file owner and group.

```bash
chown user file.txt           # Change owner
chown user:group file.txt     # Change owner and group
chown :group file.txt         # Change group only
chown -R user directory/      # Recursive
chown -v user file.txt        # Verbose
```

### chgrp - Change Group

Change file group.

```bash
chgrp group file.txt          # Change group
chgrp -R group directory/     # Recursive
```

---

## Viewing Files

### cat - Concatenate and Display

Display file contents.

```bash
cat file.txt                  # Display file
cat file1.txt file2.txt       # Display multiple files
cat -n file.txt               # Number lines
cat -b file.txt               # Number non-blank lines
cat -s file.txt               # Squeeze blank lines
cat -A file.txt               # Show all characters (including special)
cat file.txt > newfile.txt    # Copy file
```

### less - View File Interactively

View file with pagination.

```bash
less file.txt                 # Open file
# Navigation:
# q - Quit
# Space - Page down
# b - Page up
# /pattern - Search forward
# ?pattern - Search backward
# n - Next match
# N - Previous match
# G - Go to end
# g - Go to start
```

### more - View File Page by Page

Simple pager.

```bash
more file.txt                 # View file
# Space - Next page
# Enter - Next line
# q - Quit
```

### head - Display Beginning of File

Show first lines of file.

```bash
head file.txt                 # First 10 lines
head -n 5 file.txt           # First 5 lines
head -c 100 file.txt         # First 100 bytes
head -n -5 file.txt          # All except last 5 lines
```

### tail - Display End of File

Show last lines of file.

```bash
tail file.txt                 # Last 10 lines
tail -n 5 file.txt            # Last 5 lines
tail -f file.txt              # Follow file as it grows (for logs)
tail -n +5 file.txt           # From line 5 to end
tail -c 100 file.txt          # Last 100 bytes
```

---

## File Search

### find - Search for Files

Search for files and directories.

```bash
# Basic search
find /path -name "filename"   # Find by name
find /path -name "*.txt"      # Find by pattern
find /path -iname "FILE"      # Case insensitive

# By type
find /path -type f            # Files only
find /path -type d            # Directories only
find /path -type l            # Symbolic links only

# By size
find /path -size +10M         # Larger than 10MB
find /path -size -1M          # Smaller than 1MB
find /path -size 100M         # Exactly 100MB

# By time
find /path -mtime -7          # Modified in last 7 days
find /path -mtime +30         # Modified more than 30 days ago
find /path -atime -7          # Accessed in last 7 days

# By permissions
find /path -perm 755          # With specific permissions
find /path -perm -u+x         # With user execute

# By owner
find /path -user username     # Owned by user
find /path -group groupname   # Owned by group

# Execute command on results
find /path -name "*.txt" -rm              # Delete found files
find /path -name "*.txt" -ls              # List found files
find /path -name "*.txt" -exec cat {} \;  # Cat found files

# Common combinations
find . -type f -name "*.log" -mtime +30   # Old log files
find . -type d -empty                      # Empty directories
find . -type f -perm 777                    # World-writable files
```

### locate - Quick File Search

Search using database (faster than find).

```bash
locate filename               # Find file
locate -i filename           # Case insensitive
locate -c pattern            # Count matches
locate -r regex              # Regex search

# Update database
sudo updatedb                # Update locate database
```

### which - Locate Command

Find path to executable.

```bash
which ls                     # Path to ls
which python                 # Path to python
which -a ls                  # All occurrences
```

### whereis - Locate Binary/Source/Man

Find command locations.

```bash
whereis ls                   # Find binary, source, man page
whereis -b ls                # Binary only
whereis -m ls                # Man page only
```

---

## System Information

### uname - System Information

Display system information.

```bash
uname                        # Kernel name
uname -a                     # All information
uname -r                     # Kernel release
uname -v                     # Kernel version
uname -m                     # Machine hardware
uname -n                     # Network node hostname
uname -p                     # Processor type
```

### hostname - System Hostname

Display or set hostname.

```bash
hostname                     # Display hostname
hostname -f                  # FQDN (fully qualified domain name)
hostname -i                  # IP address
```

### df - Disk Free

Display disk space usage.

```bash
df                           # Disk usage in 1K blocks
df -h                        # Human-readable
df -H                        # Human-readable (powers of 1000)
df -T                        # Show filesystem type
df -i                        # Show inode usage
df -h /path                  # Specific filesystem
```

### du - Disk Usage

Display directory space usage.

```bash
du /path                     # Usage in blocks
du -h /path                  # Human-readable
du -sh /path                 # Summary, human-readable
du -ah /path                 # All files, human-readable
du -max-depth=1 /path        # Only show top level
du -h --max-depth=1 | sort -hr  # Sort by size
```

### free - Memory Usage

Display memory usage.

```bash
free                         # Memory in bytes
free -h                      # Human-readable
free -m                      # In megabytes
free -g                      # In gigabytes
free -s 2                    # Update every 2 seconds
```

### top - Process Monitor

Interactive process monitor.

```bash
top                          # Start top
# Key shortcuts:
# q - Quit
# k - Kill process
# M - Sort by memory
# P - Sort by CPU
# h - Help
```

### htop - Interactive Process Monitor

Enhanced process monitor (colors, mouse).

```bash
htop                         # Start htop
# Similar to top but with better UI
```

---

## Process Management

### ps - Process Status

Display running processes.

```bash
ps                           # Current user's processes
ps aux                      # All processes
ps -ef                      # All processes (full format)
ps -u username              # Processes for user
ps -p PID                   # Specific process
ps -C command               # Processes by command name
ps aux | grep process       # Filter processes
```

### kill - Terminate Process

Send signals to processes.

```bash
kill PID                     # Default SIGTERM (15)
kill -9 PID                  # SIGKILL (force kill)
kill -l                      # List signals
kill -SIGTERM PID            # Send specific signal
```

### killall - Kill by Name

Kill processes by name.

```bash
killall processname          # Kill all processes with name
killall -9 processname       # Force kill
killall -i processname       # Interactive
```

### pkill - Kill by Pattern

Kill processes matching pattern.

```bash
pkill pattern                # Kill matching processes
pkill -9 pattern             # Force kill
pkill -u username           # Kill user's processes
```

### pgrep - Find Process by Name

Find process IDs by name.

```bash
pgrep processname            # Find PID
pgrep -l processname         # Show name and PID
pgrep -u username process    # User's processes
```

---

## Network Commands

### ping - Test Network Connectivity

Test network connectivity.

```bash
ping hostname                # Ping host
ping -c 5 hostname           # Ping 5 times
ping -i 2 hostname           # Interval 2 seconds
ping -s 1000 hostname        # Packet size 1000 bytes
```

### ifconfig / ip - Network Configuration

Configure network interfaces.

```bash
# ifconfig (older)
ifconfig                     # Show interfaces
ifconfig eth0                # Show specific interface

# ip (newer)
ip addr show                 # Show interfaces
ip link show                 # Show links
ip route show                # Show routing table
```

### netstat - Network Statistics

Network connections and statistics.

```bash
netstat                      # All connections
netstat -t                   # TCP connections
netstat -u                   # UDP connections
netstat -l                   # Listening ports
netstat -p                   # Show PID/program name
netstat -an                  # All numeric
netstat -tuln                # TCP/UDP listening, numeric
```

### ss - Socket Statistics

Modern replacement for netstat.

```bash
ss                           # Socket statistics
ss -t                        # TCP sockets
ss -u                        # UDP sockets
ss -l                        # Listening sockets
ss -p                        # Show process
ss -tuln                     # TCP/UDP listening, numeric
```

### curl - Transfer Data

Transfer data from URLs.

```bash
curl url                     # Download file (display)
curl -O url                  # Download with original name
curl -o filename url         # Download with custom name
curl -I url                  # Headers only
curl -X POST url             # POST request
curl -d "data" url           # POST data
curl -H "Header: value" url  # Custom header
```

### wget - Download Files

Download files from web.

```bash
wget url                     # Download file
wget -O filename url         # Save as filename
wget -c url                  # Resume download
wget -b url                  # Background download
wget -r url                  # Recursive download
wget -m url                  # Mirror website
```

### ssh - Secure Shell

Remote login.

```bash
ssh user@host                # Connect to host
ssh -p 2222 user@host        # Custom port
ssh -i key.pem user@host     # Use identity file
ssh-keygen                   # Generate SSH key
ssh-copy-id user@host        # Copy key to host
```

### scp - Secure Copy

Copy files over SSH.

```bash
scp file.txt user@host:/path     # Upload
scp user@host:/path/file.txt .   # Download
scp -r dir/ user@host:/path/    # Upload directory
scp -P 2222 file.txt user@host  # Custom port
```

---

## Text Processing

### grep - Search Text

Search for patterns in files.

```bash
grep "pattern" file.txt      # Search for pattern
grep -i "pattern" file.txt   # Case insensitive
grep -r "pattern" /path      # Recursive search
grep -n "pattern" file.txt   # Show line numbers
grep -c "pattern" file.txt   # Count matches
grep -v "pattern" file.txt   # Invert match
grep -l "pattern" *.txt      # Show matching filenames
grep -E "pattern1|pattern2"  # Extended regex
grep -o "pattern" file.txt   # Show only match
```

### sed - Stream Editor

Text transformation.

```bash
sed 's/old/new/' file.txt   # Replace first occurrence
sed 's/old/new/g' file.txt  # Replace all
sed '3d' file.txt            # Delete line 3
sed '/pattern/d' file.txt   # Delete matching lines
sed -n '5p' file.txt        # Print line 5
sed -i 's/old/new/g' file.txt  # Edit in place
```

### awk - Text Processing

Pattern scanning and processing.

```bash
awk '{print $1}' file.txt    # Print first field
awk -F',' '{print $1}' file.txt  # Comma separator
awk '/pattern/' file.txt    # Print matching lines
awk '{sum+=$1} END {print sum}' file.txt  # Sum column
awk 'NR==5' file.txt        # Print line 5
awk 'NR==5,NR==10' file.txt # Print lines 5-10
```

### sort - Sort Lines

Sort lines of text.

```bash
sort file.txt                # Sort alphabetically
sort -n file.txt             # Sort numerically
sort -r file.txt             # Reverse order
sort -k2 file.txt            # Sort by field 2
sort -u file.txt             # Unique lines
sort -h file.txt             # Human-readable numbers
```

### uniq - Filter Duplicates

Filter adjacent duplicate lines.

```bash
uniq file.txt                # Remove adjacent duplicates
uniq -c file.txt             # Count occurrences
uniq -d file.txt             # Show only duplicates
uniq -u file.txt             # Show only unique
```

### cut - Extract Columns

Extract specific columns.

```bash
cut -d',' -f1 file.txt      # First field (comma)
cut -d':' -f1,3 file.txt    # Fields 1 and 3 (colon)
cut -c1-5 file.txt          # Characters 1-5
cut -c1,3,5 file.txt         # Characters 1, 3, 5
```

### wc - Word Count

Count lines, words, characters.

```bash
wc file.txt                  # Lines, words, bytes
wc -l file.txt               # Lines only
wc -w file.txt               # Words only
wc -c file.txt               # Bytes only
wc -m file.txt               # Characters only
```

### tr - Translate Characters

Translate or delete characters.

```bash
tr 'a-z' 'A-Z' < file.txt   # Lowercase to uppercase
tr -d '0-9' < file.txt      # Delete digits
tr -s ' ' < file.txt        # Squeeze spaces
tr '\n' ' ' < file.txt      # Newlines to spaces
```

---

## Archives and Compression

### tar - Archive Files

Create and extract archives.

```bash
# Create archive
tar -cvf archive.tar files/   # Create
tar -czvf archive.tar.gz files/  # Create with gzip
tar -cjvf archive.tar.bz2 files/ # Create with bzip2

# Extract archive
tar -xvf archive.tar          # Extract
tar -xzvf archive.tar.gz      # Extract gzip
tar -xjvf archive.tar.bz2     # Extract bzip2

# List contents
tar -tvf archive.tar          # List
tar -tzvf archive.tar.gz      # List gzip

# Extract specific file
tar -xvf archive.tar file.txt

# Extract to specific directory
tar -xvf archive.tar -C /path/
```

### gzip - Compress with Gzip

Compress files with gzip.

```bash
gzip file.txt                # Compress (creates file.txt.gz)
gzip -d file.txt.gz          # Decompress
gzip -k file.txt             # Keep original
gzip -9 file.txt             # Best compression
gzip -1 file.txt             # Fastest compression
gunzip file.txt.gz           # Decompress
```

### gunzip - Decompress Gzip

Decompress gzip files.

```bash
gunzip file.txt.gz           # Decompress
gunzip -k file.txt.gz        # Keep original
```

### zip - Create Zip Archives

Create zip archives.

```bash
zip archive.zip file.txt     # Create zip
zip -r archive.zip dir/      # Recursive
zip -e archive.zip file.txt  # Encrypt
```

### unzip - Extract Zip Archives

Extract zip archives.

```bash
unzip archive.zip            # Extract
unzip -l archive.zip         # List contents
unzip -d /path/ archive.zip  # Extract to directory
```

---

## Disk Usage

### df - Disk Free

Display disk space.

```bash
df                          # Disk usage
df -h                       # Human-readable
df -T                       # Filesystem type
df -i                       # Inode usage
```

### du - Disk Usage

Display directory usage.

```bash
du /path                    # Usage
du -h /path                 # Human-readable
du -sh /path                # Summary
du -ah /path                # All files
du --max-depth=1 /path      # Top level only
```

---

## User Management

### whoami - Current User

Display current username.

```bash
whoami                      # Current user
```

### who - Who is Logged In

Display logged in users.

```bash
who                         # Who is logged in
who -a                      # All information
who -b                      # Last boot
```

### w - Who is Logged In and What

Display who is logged in and what they're doing.

```bash
w                           # Who and what
w user                      # Specific user
```

### id - User/Group IDs

Display user and group IDs.

```bash
id                          # Current user IDs
id username                 # Specific user
id -u                       # User ID only
id -g                       # Group ID only
```

### su - Switch User

Switch to another user.

```bash
su                          # Switch to root
su -                        # Switch to root with environment
su - user                   # Switch to user with environment
su -c command               # Run command as user
```

### sudo - Execute as Superuser

Execute command as superuser.

```bash
sudo command                 # Run as root
sudo -u user command         # Run as specific user
sudo -i                      # Interactive shell
sudo -s                      # Shell
```

---

## Package Management

### apt (Debian/Ubuntu)

Package manager for Debian-based systems.

```bash
sudo apt update             # Update package list
sudo apt upgrade            # Upgrade packages
sudo apt install package    # Install package
sudo apt remove package     # Remove package
sudo apt purge package      # Remove with config
sudo apt autoremove         # Remove unused packages
apt search keyword          # Search packages
apt show package            # Package information
sudo apt full-upgrade       # Full upgrade (including dependencies)
sudo apt clean              # Clean downloaded packages
sudo apt autoclean          # Clean old downloaded packages
```

---

## Summary

This reference covers the essential Linux commands needed for daily command line operations. Practice these commands regularly to build proficiency. For more detailed information on any command, use the man pages:

```bash
man command                  # View manual page
man -k keyword              # Search man pages
command --help              # Show help
```
