# Bash Kata: Conditionals

**Topics:** If statements, case statements, test operators

---

## Exercise 1: Simple if statement

**Problem:** Check if a number is positive. If yes, print "Positive number". Test with the number 5.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: If-else statement

**Problem:** Check if a file exists. If it exists, print "File exists". Otherwise, print "File does not exist". Test with a file called `test.txt`.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: If-elif-else

**Problem:** Check a number and print:
- "Positive" if > 0
- "Negative" if < 0
- "Zero" if == 0

Test with different numbers.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: String comparison

**Problem:** Compare two strings. Print "Strings are equal" if they match, otherwise print "Strings are different".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Numeric comparison operators

**Problem:** Given two numbers, print:
- "A is greater than B"
- "A is less than B"
- "A equals B"

Use appropriate comparison operators.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Logical operators

**Problem:** Check if a file exists AND is readable. Print "File exists and is readable" if true. Otherwise print "File does not exist or is not readable".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: Case statement

**Problem:** Create a case statement that checks a single character:
- 'y' or 'Y' prints "Yes"
- 'n' or 'N' prints "No"
- Otherwise prints "Invalid input"

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: Multiple conditions

**Problem:** Check if a number is between 10 and 20 (inclusive). Print "In range" if true, otherwise "Out of range".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 9: File type checks

**Problem:** Check if a path is:
- A regular file
- A directory
- Neither

Print the appropriate message.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 10: Nested conditionals

**Problem:** Check if a directory exists. If it does, check if it's writable. Print appropriate messages for each case.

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
num=5
if [ $num -gt 0 ]; then
    echo "Positive number"
fi
```

### Solution 2
```bash
if [ -f test.txt ]; then
    echo "File exists"
else
    echo "File does not exist"
fi
```

### Solution 3
```bash
num=0
if [ $num -gt 0 ]; then
    echo "Positive"
elif [ $num -lt 0 ]; then
    echo "Negative"
else
    echo "Zero"
fi
```

### Solution 4
```bash
str1="hello"
str2="world"
if [ "$str1" = "$str2" ]; then
    echo "Strings are equal"
else
    echo "Strings are different"
fi
```

### Solution 5
```bash
a=10
b=5
if [ $a -gt $b ]; then
    echo "A is greater than B"
elif [ $a -lt $b ]; then
    echo "A is less than B"
else
    echo "A equals B"
fi
```

### Solution 6
```bash
if [ -f test.txt ] && [ -r test.txt ]; then
    echo "File exists and is readable"
else
    echo "File does not exist or is not readable"
fi
```

### Solution 7
```bash
char='y'
case $char in
    [yY])
        echo "Yes"
        ;;
    [nN])
        echo "No"
        ;;
    *)
        echo "Invalid input"
        ;;
esac
```

### Solution 8
```bash
num=15
if [ $num -ge 10 ] && [ $num -le 20 ]; then
    echo "In range"
else
    echo "Out of range"
fi
```

### Solution 9
```bash
path="/tmp"
if [ -f "$path" ]; then
    echo "It's a regular file"
elif [ -d "$path" ]; then
    echo "It's a directory"
else
    echo "Neither"
fi
```

### Solution 10
```bash
dir="/tmp"
if [ -d "$dir" ]; then
    echo "Directory exists"
    if [ -w "$dir" ]; then
        echo "Directory is writable"
    else
        echo "Directory is not writable"
    fi
else
    echo "Directory does not exist"
fi
```

</details>
