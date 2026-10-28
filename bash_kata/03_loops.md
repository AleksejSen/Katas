# Bash Kata: Loops

**Topics:** For loops, while loops, iterating over data

---

## Exercise 1: Basic for loop

**Problem:** Write a for loop that prints numbers from 1 to 10, each on a new line.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: For loop with file list

**Problem:** Write a for loop that iterates over all .txt files in the current directory and prints their names.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: For loop with array

**Problem:** Create an array with 5 colors (red, green, blue, yellow, purple). Use a for loop to print each color prefixed with "Color: ".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: While loop with counter

**Problem:** Write a while loop that counts down from 10 to 1, printing each number. After the loop, print "Liftoff!".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: While loop reading file

**Problem:** Create a file called `items.txt` with 3 lines: apple, banana, cherry. Write a while loop that reads each line and prints "I like [item]".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Nested loops

**Problem:** Write nested loops to print a multiplication table for numbers 1-5. Format: "1 x 1 = 1", "1 x 2 = 2", etc.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: Loop with break and continue

**Problem:** Write a loop from 1 to 20 that:
- Skips even numbers (continue)
- Stops when the number is greater than 15 (break)

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: C-style for loop

**Problem:** Use a C-style for loop to print even numbers from 0 to 20.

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
for i in {1..10}; do
    echo $i
done
```

### Solution 2
```bash
for file in *.txt; do
    echo "$file"
done
```

### Solution 3
```bash
colors=("red" "green" "blue" "yellow" "purple")
for color in "${colors[@]}"; do
    echo "Color: $color"
done
```

### Solution 4
```bash
count=10
while [ $count -ge 1 ]; do
    echo $count
    ((count--))
done
echo "Liftoff!"
```

### Solution 5
```bash
echo -e "apple\nbanana\ncherry" > items.txt
while IFS= read -r item; do
    echo "I like $item"
done < items.txt
```

### Solution 6
```bash
for i in {1..5}; do
    for j in {1..5}; do
        echo "$i x $j = $((i * j))"
    done
done
```

### Solution 7
```bash
for i in {1..20}; do
    if [ $((i % 2)) -eq 0 ]; then
        continue
    fi
    if [ $i -gt 15 ]; then
        break
    fi
    echo $i
done
```

### Solution 8
```bash
for ((i=0; i<=20; i+=2)); do
    echo $i
done
```

</details>
