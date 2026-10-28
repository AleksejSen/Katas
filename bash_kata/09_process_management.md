# Bash Kata: Process Management

**Topics:** Background jobs, signals, process control

---

## Exercise 1: Running commands in background

**Problem:** Run the `sleep 10` command in the background. Print its PID.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: Listing processes

**Problem:** List all running processes for the current user. Filter for processes containing "bash".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: Killing a process

**Problem:** Start a background process (sleep 100). Find its PID and kill it using SIGTERM.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Wait command

**Problem:** Start two background sleep processes with different durations. Use wait to wait for both to complete, then print "Done".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Process exit status

**Problem:** Run a command that fails (e.g., `ls /nonexistent`). Capture and print its exit status.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Running multiple commands in parallel

**Problem:** Run three commands in parallel using `&`:
- `sleep 2 && echo "Task 1 done"`
- `sleep 3 && echo "Task 2 done"`
- `sleep 1 && echo "Task 3 done"`

Wait for all to complete.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: Trap signals

**Problem:** Create a script that traps SIGINT (Ctrl+C). When Ctrl+C is pressed, print "Interrupt signal received" and exit gracefully.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: Job control

**Problem:** Start a long-running process in the background. Use jobs command to list it. Bring it to foreground with fg.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 9: Process substitution with sleep

**Problem:** Use process substitution to run two sleep commands simultaneously and wait for both to complete.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 10: Monitoring process completion

**Problem:** Start a background process. Check if it's still running every second until it completes. Print when it's done.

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
sleep 10 &
echo "PID: $!"
```

### Solution 2
```bash
ps -u $USER | grep bash
```

### Solution 3
```bash
sleep 100 &
pid=$!
kill $pid
```

### Solution 4
```bash
sleep 2 &
pid1=$!
sleep 3 &
pid2=$!
wait $pid1 $pid2
echo "Done"
```

### Solution 5
```bash
ls /nonexistent
echo "Exit status: $?"
```

### Solution 6
```bash
sleep 2 && echo "Task 1 done" &
sleep 3 && echo "Task 2 done" &
sleep 1 && echo "Task 3 done" &
wait
echo "All tasks completed"
```

### Solution 7
```bash
trap 'echo "Interrupt signal received"; exit' SIGINT
while true; do
    echo "Running... (Press Ctrl+C to stop)"
    sleep 1
done
```

### Solution 8
```bash
sleep 100 &
jobs
fg %1
```

### Solution 9
```bash
sleep 2 &
sleep 3 &
wait
```

### Solution 10
```bash
sleep 5 &
pid=$!
while kill -0 $pid 2>/dev/null; do
    echo "Process $pid is running..."
    sleep 1
done
echo "Process $pid has completed"
```

</details>
