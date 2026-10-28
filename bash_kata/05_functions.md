# Bash Kata: Functions

**Topics:** Functions, parameters, return values

---

## Exercise 1: Basic function

**Problem:** Create a function called `greet` that prints "Hello, World!". Call the function.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: Function with parameters

**Problem:** Create a function called `greet_person` that takes a name as a parameter and prints "Hello, [name]!". Call it with your name.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: Function with multiple parameters

**Problem:** Create a function called `add` that takes two numbers and prints their sum. Call it with 5 and 3.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Function with return value

**Problem:** Create a function called `is_even` that takes a number and returns 0 if even, 1 if odd. Use the return value to print "Even" or "Odd".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Function with local variables

**Problem:** Create a function that uses a local variable `count` initialized to 0, increments it, and prints it. Call the function twice to show it doesn't persist.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Function with default parameter

**Problem:** Create a function called `greet` that takes an optional name parameter. If no name is provided, default to "Guest". Print "Hello, [name]!".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: Function that outputs to stdout

**Problem:** Create a function called `get_current_time` that outputs the current time. Capture the output in a variable and print it.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: Recursive function

**Problem:** Create a recursive function called `factorial` that calculates the factorial of a number. Call it with 5.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 9: Function with array parameter

**Problem:** Create a function called `print_array` that takes an array as a parameter and prints all its elements. Pass an array of 3 fruits to it.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 10: Function library pattern

**Problem:** Create a function called `square` that squares a number. Create another function called `cube` that cubes a number. Call both functions with the number 3.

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
greet() {
    echo "Hello, World!"
}
greet
```

### Solution 2
```bash
greet_person() {
    echo "Hello, $1!"
}
greet_person "Alex"
```

### Solution 3
```bash
add() {
    echo $(($1 + $2))
}
add 5 3
```

### Solution 4
```bash
is_even() {
    if [ $(($1 % 2)) -eq 0 ]; then
        return 0
    else
        return 1
    fi
}
is_even 4
if [ $? -eq 0 ]; then
    echo "Even"
else
    echo "Odd"
fi
```

### Solution 5
```bash
increment_count() {
    local count=0
    ((count++))
    echo "Count: $count"
}
increment_count
increment_count
```

### Solution 6
```bash
greet() {
    local name=${1:-"Guest"}
    echo "Hello, $name!"
}
greet
greet "Alice"
```

### Solution 7
```bash
get_current_time() {
    date +%H:%M:%S
}
current_time=$(get_current_time)
echo "Current time: $current_time"
```

### Solution 8
```bash
factorial() {
    if [ $1 -le 1 ]; then
        echo 1
    else
        local prev=$(factorial $(($1 - 1)))
        echo $(($1 * prev))
    fi
}
result=$(factorial 5)
echo "Factorial of 5: $result"
```

### Solution 9
```bash
print_array() {
    local arr=("$@")
    for item in "${arr[@]}"; do
        echo "$item"
    done
}
fruits=("apple" "banana" "cherry")
print_array "${fruits[@]}"
```

### Solution 10
```bash
square() {
    echo $(($1 * $1))
}
cube() {
    echo $(($1 * $1 * $1))
}
echo "Square of 3: $(square 3)"
echo "Cube of 3: $(cube 3)"
```

</details>
