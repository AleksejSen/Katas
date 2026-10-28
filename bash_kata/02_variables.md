# Bash Kata: Variables

**Topics:** Variables, environment variables, string manipulation

---

## Exercise 1: Variable assignment and usage

**Problem:** Create a variable called `name` with your name. Create a variable called `age` with your age. Print a message "My name is X and I am Y years old".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: Environment variables

**Problem:** Print the value of the `HOME` environment variable. Print the value of the `PATH` environment variable. Create a custom environment variable called `MY_VAR` with value "custom_value". Export it and verify it's set.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: String manipulation

**Problem:** Given the string "Hello World, Bash is Great":
- Extract "World" from it
- Get the length of the string
- Replace "Bash" with "Shell"
- Convert to uppercase

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Command substitution

**Problem:** Use command substitution to:
- Store the current date in a variable
- Store the number of files in the current directory in a variable
- Print both variables in a single echo statement

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Arithmetic operations

**Problem:** Create variables `x=10` and `y=5`. Calculate and print:
- Sum
- Difference
- Product
- Quotient
- Modulus

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Default values

**Problem:** Create a script that:
- Sets a variable `greeting` to "Hello" if it's not already set
- Prints the greeting
- If the user provides a first argument, use that as the greeting instead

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
name="Your Name"
age=25
echo "My name is $name and I am $age years old"
```

### Solution 2
```bash
echo $HOME
echo $PATH
export MY_VAR="custom_value"
echo $MY_VAR
```

### Solution 3
```bash
str="Hello World, Bash is Great"
echo ${str:6:5}  # Extract "World"
echo ${#str}     # Length
echo ${str/Bash/Shell}  # Replace
echo ${str^^}   # Uppercase
```

### Solution 4
```bash
current_date=$(date)
file_count=$(ls | wc -l)
echo "Date: $current_date, Files: $file_count"
```

### Solution 5
```bash
x=10
y=5
echo "Sum: $((x + y))"
echo "Difference: $((x - y))"
echo "Product: $((x * y))"
echo "Quotient: $((x / y))"
echo "Modulus: $((x % y))"
```

### Solution 6
```bash
greeting=${1:-"Hello"}
echo "$greeting"
```

</details>
