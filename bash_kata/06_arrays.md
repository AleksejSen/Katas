# Bash Kata: Arrays

**Topics:** Arrays, array operations

---

## Exercise 1: Creating and accessing arrays

**Problem:** Create an array with 5 numbers: 10, 20, 30, 40, 50. Print the first element, third element, and the entire array.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 2: Array length

**Problem:** Create an array of weekdays (Monday through Friday). Print the length of the array.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 3: Iterating over arrays

**Problem:** Create an array of 4 programming languages. Use a for loop to print each language prefixed with "Language: ".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 4: Adding elements to arrays

**Problem:** Start with an empty array. Add three colors one by one: red, green, blue. Print the final array.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 5: Removing elements from arrays

**Problem:** Create an array with numbers 1-5. Remove the third element and print the resulting array.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 6: Array slicing

**Problem:** Create an array with numbers 1-10. Print elements from index 2 to 5 (3rd to 6th elements).

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 7: Associative arrays (dictionary)

**Problem:** Create an associative array with:
- name="John"
- age=30
- city="NYC"

Print each key-value pair.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 8: Finding elements in array

**Problem:** Create an array with some names. Check if "Alice" is in the array and print "Found" or "Not found".

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 9: Sorting an array

**Problem:** Create an array with unsorted numbers: 5, 2, 8, 1, 9. Sort the array and print the sorted result.

**Your solution:**

```bash
# Write your solution here
```

---

## Exercise 10: Merging arrays

**Problem:** Create two arrays with different elements. Merge them into a single array and print the result.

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
numbers=(10 20 30 40 50)
echo "First: ${numbers[0]}"
echo "Third: ${numbers[2]}"
echo "All: ${numbers[@]}"
```

### Solution 2
```bash
weekdays=("Monday" "Tuesday" "Wednesday" "Thursday" "Friday")
echo "Length: ${#weekdays[@]}"
```

### Solution 3
```bash
languages=("Python" "JavaScript" "Go" "Rust")
for lang in "${languages[@]}"; do
    echo "Language: $lang"
done
```

### Solution 4
```bash
colors=()
colors+=("red")
colors+=("green")
colors+=("blue")
echo "${colors[@]}"
```

### Solution 5
```bash
numbers=(1 2 3 4 5)
unset numbers[2]
echo "${numbers[@]}"
```

### Solution 6
```bash
numbers=(1 2 3 4 5 6 7 8 9 10)
echo "${numbers[@]:2:4}"
```

### Solution 7
```bash
declare -A person
person[name]="John"
person[age]=30
person[city]="NYC"
for key in "${!person[@]}"; do
    echo "$key: ${person[$key]}"
done
```

### Solution 8
```bash
names=("Bob" "Alice" "Charlie")
if [[ " ${names[@]} " =~ " Alice " ]]; then
    echo "Found"
else
    echo "Not found"
fi
```

### Solution 9
```bash
numbers=(5 2 8 1 9)
IFS=$'\n' sorted=($(sort -n <<<"${numbers[*]}"))
echo "${sorted[@]}"
```

### Solution 10
```bash
arr1=(1 2 3)
arr2=(4 5 6)
merged=("${arr1[@]}" "${arr2[@]}")
echo "${merged[@]}"
```

</details>
