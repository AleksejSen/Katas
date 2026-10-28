# Process Management Reference

This reference covers process management including background jobs, signals, and process control in bash.

## Table of Contents

1. [Background Processes](#background-processes)
2. [Process Information](#process-information)
3. [Signals](#signals)
4. [Job Control](#job-control)
5. [Wait Command](#wait-command)
6. [Exit Status](#exit-status)
7. [Traps](#traps)

---

## Background Processes

### Running in Background

```bash
# Run command in background
command &

# Example
sleep 10 &

# Get PID of last background process
echo $!
```

### Multiple Background Processes

```bash
# Start multiple background jobs
sleep 5 &
job1=$!

sleep 10 &
job2=$!

sleep 15 &
job3=$!
```

### Disowning Jobs

```bash
# Start job in background
long_command &

# Disown from shell (continues running after shell exit)
disown

# Disown specific job
disown %1
```

### No Hangup (nohup)

```bash
# Run command immune to hangup signal
nohup command &

# Output to file
nohup command > output.log 2>&1 &
```

---

## Process Information

### ps - Process Status

```bash
# List current user's processes
ps

# List all processes
ps aux

# List with specific format
ps -eo pid,ppid,cmd

# Filter processes
ps aux | grep bash
```

### ps Output Fields

```bash
USER        # User running process
PID         # Process ID
%CPU        # CPU usage
%MEM        # Memory usage
VSZ         # Virtual memory size
RSS         # Resident set size
TTY         # Terminal type
STAT        # Process state
START       # Start time
TIME        # CPU time
COMMAND     # Command name
```

### pgrep - Find Process by Name

```bash
# Find process ID by name
pgrep bash

# Find all matching processes
pgrep -l bash

# Match exact name
pgrep -x bash
```

### pidof - Find PID of Program

```bash
# Get PID of running program
pidof bash

# Get multiple PIDs
pidof apache2
```

### top/htop - Monitor Processes

```bash
# Interactive process monitor
top

# Better top with colors
htop

# Specific user
top -u username
```

---

## Signals

### Common Signals

```bash
SIGHUP (1)      # Hangup detected
SIGINT (2)      # Interrupt from keyboard (Ctrl+C)
SIGQUIT (3)     # Quit from keyboard
SIGKILL (9)     # Kill signal (cannot be caught)
SIGTERM (15)    # Termination signal
SIGSTOP (19)    # Stop process
SIGCONT (18)    # Continue stopped process
```

### Sending Signals

```bash
# Send SIGTERM (default)
kill PID

# Send specific signal
kill -9 PID                    # SIGKILL
kill -15 PID                   # SIGTERM
kill -1 PID                    # SIGHUP

# By name
kill -SIGTERM PID
kill -SIGKILL PID
```

### kill Examples

```bash
# Terminate process gracefully
kill 1234

# Force kill
kill -9 1234

# Kill by name
pkill process_name
killall process_name

# Interactive kill
killall -i process_name
```

### pkill - Kill by Pattern

```bash
# Kill processes matching pattern
pkill pattern

# Kill by user
pkill -u username

# Kill by terminal
pkill -t pts/0

# Interactive
pkill -i pattern
```

### killall - Kill by Name

```bash
# Kill all processes with name
killall firefox

# Kill with signal
killall -9 firefox

# Verify before killing
killall -i firefox

# Kill by user
killall -u username process_name
```

---

## Job Control

### jobs - List Jobs

```bash
# List background jobs
jobs

# List with process IDs
jobs -l

# List stopped jobs
jobs -s
```

### fg - Foreground

```bash
# Bring last job to foreground
fg

# Bring specific job to foreground
fg %1
fg %job_name

# Bring last stopped job
fg %+ or fg %%
```

### bg - Background

```bash
# Resume stopped job in background
bg

# Resume specific job
bg %1
bg %job_name
```

### Job References

```bash
%n      # Job number n
%str    # Job starting with str
%?str   # Job containing str
%% or %+ # Current job
%-      # Previous job
```

### Job Control Examples

```bash
# Start job
sleep 100 &
jobs                         # See job [1]
fg %1                        # Bring to foreground
Ctrl+Z                       # Stop job
bg                           # Resume in background
```

---

## Wait Command

### Basic Wait

```bash
# Wait for all background jobs
command1 &
command2 &
wait

echo "All done"
```

### Wait for Specific Job

```bash
# Start jobs
sleep 5 &
pid1=$!

sleep 10 &
pid2=$!

# Wait for specific job
wait $pid1
echo "First job done"

wait $pid2
echo "Second job done"
```

### Wait with Exit Status

```bash
# Wait and check exit status
command &
pid=$!
wait $pid
status=$?

if [ $status -eq 0 ]; then
    echo "Success"
else
    echo "Failed with status $status"
fi
```

### Wait for Multiple Jobs

```bash
# Start multiple jobs
for i in {1..5}; do
    sleep $i &
    pids+=($!)
done

# Wait for all
for pid in "${pids[@]}"; do
    wait $pid
done

echo "All jobs completed"
```

---

## Exit Status

### Checking Exit Status

```bash
# Run command
command

# Check exit status
echo $?

# Use in condition
if command; then
    echo "Success"
else
    echo "Failed"
fi
```

### Exit Status Values

```bash
0       # Success
1-255   # Failure (various meanings)
```

### Common Exit Codes

```bash
0       # Success
1       # General error
2       # Misuse of shell command
126     # Command invoked cannot execute
127     # Command not found
128     # Invalid exit argument
130     # Killed by Ctrl+C (SIGINT)
```

### Using Exit Status in Scripts

```bash
# Check specific exit code
command
if [ $? -eq 0 ]; then
    echo "Success"
elif [ $? -eq 1 ]; then
    echo "General error"
fi

# Use && and ||
command && echo "Success" || echo "Failed"

# Set exit on error
set -e
command1
command2
# If command1 fails, script exits
```

### Exit Command

```bash
# Exit with success
exit 0

# Exit with error
exit 1

# Exit with custom code
exit 42
```

---

## Traps

### Basic Trap

```bash
# Trap SIGINT (Ctrl+C)
trap 'echo "Interrupted"; exit' SIGINT

# Trap multiple signals
trap 'echo "Caught signal"; exit' SIGINT SIGTERM
```

### Trap Commands

```bash
# Cleanup on exit
trap 'rm -f /tmp/tempfile' EXIT

# Ignore signal
trap '' SIGINT

# Reset to default
trap - SIGINT
```

### Trap Examples

```bash
# Graceful shutdown
cleanup() {
    echo "Cleaning up..."
    rm -f /tmp/tempfile
    exit
}

trap cleanup SIGINT SIGTERM

while true; do
    echo "Running..."
    sleep 1
done
```

### Trap with Signals

```bash
# List available signals
trap -l

# Common signals to trap
trap 'echo "SIGINT"' SIGINT        # Ctrl+C
trap 'echo "SIGTERM"' SIGTERM      # kill command
trap 'echo "SIGHUP"' SIGHUP        # Terminal closed
trap 'echo "EXIT"' EXIT            # Script exit
```

### Temporary File with Trap

```bash
# Create temp file with auto-cleanup
temp_file=$(mktemp)
trap "rm -f $temp_file" EXIT

# Use temp file
echo "data" > $temp_file
process $temp_file

# File auto-deleted on exit
```

---

## Process Monitoring

### Monitoring Process Completion

```bash
# Monitor background process
sleep 10 &
pid=$!

while kill -0 $pid 2>/dev/null; do
    echo "Process $pid is running..."
    sleep 1
done

echo "Process $pid completed"
```

### Polling for Process

```bash
# Wait for process to appear
while ! pgrep process_name > /dev/null; do
    echo "Waiting for process..."
    sleep 1
done

echo "Process started"
```

### Monitoring Multiple Processes

```bash
# Monitor multiple PIDs
pids=(1234 5678 9012)

running=true
while $running; do
    running=false
    for pid in "${pids[@]}"; do
        if kill -0 $pid 2>/dev/null; then
            echo "$pid still running"
            running=true
        fi
    done
    sleep 1
done

echo "All processes completed"
```

---

## Advanced Process Management

### Process Substitution

```bash
# Use process output as file
diff <(ls dir1) <(ls dir2)

# Process substitution with background
command < <(cat file.txt) &
```

### Parallel Execution

```bash
# Run commands in parallel
command1 &
command2 &
command3 &
wait

# Using xargs for parallel
cat files.txt | xargs -P 4 -I {} process {}
```

### Process Groups

```bash
# Run in process group
set -m
command &
jobs -l                        # Shows process group ID
```

### Nice and Renice

```bash
# Run with lower priority
nice -n 10 command

# Change priority of running process
renice -n 5 -p PID
```

---

## Summary of Key Concepts

1. **Background Processes**: Use `&` to run in background
2. **Process ID**: `$!` gives PID of last background job
3. **ps**: View process information
4. **kill**: Send signals to processes (SIGTERM, SIGKILL)
5. **jobs**: List background jobs
6. **fg/bg**: Move jobs between foreground and background
7. **wait**: Wait for background jobs to complete
8. **Exit Status**: `$?` holds exit code of last command
9. **Traps**: Catch signals for cleanup or handling
10. **nohup**: Run immune to hangup signals
