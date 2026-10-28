# Linux Kata: System Monitoring and Information

**Topics:** System information, process monitoring, disk usage, memory usage

---

## Exercise 1: System Information

**Problem:**
1. Display system kernel name and version
2. Display all system information
3. Display machine hardware name
4. Display processor type
5. Display hostname

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 2: Disk Usage

**Problem:**
1. Display disk space usage for all mounted filesystems
2. Display disk usage in human-readable format
3. Display disk usage with filesystem types
4. Display inode usage
5. Check disk usage of specific directory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 3: Directory Disk Usage

**Problem:**
1. Display disk usage of current directory
2. Display disk usage in human-readable format
3. Display summary of directory usage
4. Display usage of all files in directory
5. Find the 5 largest directories in home

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 4: Memory Usage

**Problem:**
1. Display memory usage in bytes
2. Display memory usage in human-readable format
3. Display memory usage in megabytes
4. Display memory with continuous updates (every 2 seconds)
5. Check available memory

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 5: Process Information

**Problem:**
1. List all processes for current user
2. List all processes on the system
3. List processes in full format
4. Find processes by name
5. Display process tree

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 6: Process Monitoring

**Problem:**
1. Start top and observe CPU usage
2. Start htop and observe memory usage
3. Find processes using most CPU
4. Find processes using most memory
5. Monitor a specific process

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 7: Process Control

**Problem:**
1. Start a long-running process in background
2. List background jobs
3. Bring background job to foreground
4. Stop a running process
5. Kill a process by PID

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 8: User Information

**Problem:**
1. Display current username
2. Display all logged-in users
3. Display who is logged in and what they're doing
4. Display user and group IDs
5. Display last boot time

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 9: Uptime and Load

**Problem:**
1. Display system uptime
2. Display system load averages
3. Display number of users
4. Display running processes count
5. Check system load history

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 10: System Resources Summary

**Problem:**
1. Create a summary script showing: CPU, memory, disk, and load
2. Check if disk usage is above 80%
3. Check if memory usage is above 90%
4. Alert if load average is high
5. Save system status to a log file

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
uname -r
uname -a
uname -m
uname -p
hostname
```

### Solution 2
```bash
df
df -h
df -T
df -i
df -h /path/to/dir
```

### Solution 3
```bash
du .
du -h .
du -sh .
du -ah .
du -h ~ | sort -hr | head -5
```

### Solution 4
```bash
free
free -h
free -m
free -s 2
free -h | grep Mem
```

### Solution 5
```bash
ps
ps aux
ps -ef
ps -C processname
pstree
```

### Solution 6
```bash
top
htop
ps aux --sort=-%cpu | head
ps aux --sort=-%mem | head
top -p PID
```

### Solution 7
```bash
sleep 100 &
jobs
fg %1
Ctrl+Z
kill PID
```

### Solution 8
```bash
whoami
who
w
id
who -b
```

### Solution 9
```bash
uptime
uptime
uptime
uptime
uptime
```

### Solution 10
```bash
#!/bin/bash
echo "=== System Status ==="
echo "CPU Load:"
uptime
echo -e "\nMemory:"
free -h
echo -e "\nDisk:"
df -h
echo -e "\nProcesses:"
ps aux | wc -l

# Check disk usage
usage=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
if [ $usage -gt 80 ]; then
    echo "WARNING: Disk usage is ${usage}%"
fi

# Check memory
mem_usage=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
if (( $(echo "$mem_usage > 90" | bc -l) )); then
    echo "WARNING: Memory usage is ${mem_usage}%"
fi
```

</details>
