# Arrays Reference

This reference covers bash arrays including indexed arrays, associative arrays, and array operations.

## Table of Contents

1. [Indexed Arrays](#indexed-arrays)
2. [Array Operations](#array-operations)
3. [Array Iteration](#array-iteration)
4. [Associative Arrays](#associative-arrays)
5. [Array Manipulation](#array-manipulation)

---

## Indexed Arrays

### Creating Arrays

```bash
# Method 1: Parentheses
fruits=("apple" "banana" "cherry")

# Method 2: Declare
declare -a fruits
fruits=("apple" "banana" "cherry")

# Method 3: Sequential assignment
fruits[0]="apple"
fruits[1]="banana"
fruits[2]="cherry"

# Method 4: From command output
files=($(ls *.txt))
```

### Accessing Array Elements

```bash
fruits=("apple" "banana" "cherry")

# Access single element
echo ${fruits[0]}              # apple
echo ${fruits[1]}              # banana
echo ${fruits[2]}              # cherry

# Access all elements
echo ${fruits[@]}              # apple banana cherry
echo ${fruits[*]}              # apple banana cherry

# Access with index
index=1
echo ${fruits[$index]}         # banana
```

### Array Length

```bash
fruits=("apple" "banana" "cherry")

# Number of elements
echo ${#fruits[@]}             # 3

# Length of specific element
echo ${#fruits[0]}             # 5 (length of "apple")
```

### Array Indices

```bash
fruits=("apple" "banana" "cherry")

# Get all indices
echo ${!fruits[@]}             # 0 1 2

# Check if index exists
if [ -n "${fruits[2]+x}" ]; then
    echo "Index 2 exists"
fi
```

---

## Array Operations

### Adding Elements

```bash
fruits=("apple" "banana")

# Add to end
fruits+=("cherry")
fruits+=("date")

# Add at specific index
fruits[10]="elderberry"       # Creates sparse array

# Append multiple elements
fruits+=("fig" "grape")
```

### Removing Elements

```bash
fruits=("apple" "banana" "cherry")

# Remove element at index
unset fruits[1]
echo ${fruits[@]}              # apple cherry

# Remove entire array
unset fruits
```

### Array Slicing

```bash
numbers=(1 2 3 4 5 6 7 8 9 10)

# Slice from index with length
echo ${numbers[@]:2:4}         # 3 4 5 6 (start at 2, length 4)

# Slice from index to end
echo ${numbers[@]:5}           # 6 7 8 9 10

# Last n elements
echo ${numbers[@]: -3}         # 8 9 10
```

### Array Modification

```bash
fruits=("apple" "banana" "cherry")

# Replace first occurrence
echo ${fruits[@]/banana/grape}    # apple grape cherry

# Replace all occurrences
echo ${fruits[@]//a/A}            # Apple bAnA chErry

# Remove pattern
echo ${fruits[@]#a}               # pple banana cherry (remove from start)
echo ${fruits[@]%a}               # apple banan cherry (remove from end)
```

---

## Array Iteration

### Iterate Over Elements

```bash
fruits=("apple" "banana" "cherry")

# Method 1: for loop
for fruit in "${fruits[@]}"; do
    echo "Fruit: $fruit"
done

# Method 2: index-based
for i in "${!fruits[@]}"; do
    echo "Index $i: ${fruits[$i]}"
done
```

### Iterate Over Indices

```bash
fruits=("apple" "banana" "cherry")

for index in "${!fruits[@]}"; do
    echo "Index: $index, Value: ${fruits[$index]}"
done
```

### Iterate with C-style Loop

```bash
fruits=("apple" "banana" "cherry")

for ((i=0; i<${#fruits[@]}; i++)); do
    echo "${fruits[$i]}"
done
```

### Processing Arrays

```bash
# Sum array elements
numbers=(1 2 3 4 5)
sum=0
for num in "${numbers[@]}"; do
    ((sum += num))
done
echo "Sum: $sum"

# Filter array
filtered=()
for num in "${numbers[@]}"; do
    if [ $num -gt 2 ]; then
        filtered+=($num)
    fi
done
echo "${filtered[@]}"           # 3 4 5
```

---

## Associative Arrays

### Creating Associative Arrays

```bash
# Declare associative array
declare -A person

# Add key-value pairs
person[name]="John"
person[age]=30
person[city]="NYC"

# Create with initial values
declare -A colors=([red]="#FF0000" [green]="#00FF00" [blue]="#0000FF")
```

### Accessing Associative Arrays

```bash
declare -A person
person[name]="John"
person[age]=30

# Access value by key
echo ${person[name]}            # John
echo ${person[age]}             # 30

# Access all keys
echo ${!person[@]}             # name age

# Access all values
echo ${person[@]}              # John 30

# Number of elements
echo ${#person[@]}             # 2
```

### Iterating Over Associative Arrays

```bash
declare -A person
person[name]="John"
person[age]=30
person[city]="NYC"

# Iterate over keys
for key in "${!person[@]}"; do
    echo "$key: ${person[$key]}"
done

# Iterate over keys sorted
for key in $(echo "${!person[@]}" | sort); do
    echo "$key: ${person[$key]}"
done
```

### Checking Key Existence

```bash
declare -A person
person[name]="John"

# Check if key exists
if [ -n "${person[name]+x}" ]; then
    echo "Key 'name' exists"
fi

# Alternative method
if [[ -v person[name] ]]; then
    echo "Key 'name' exists"
fi
```

---

## Array Manipulation

### Copying Arrays

```bash
arr1=("a" "b" "c")

# Copy array
arr2=("${arr1[@]}")

# Modify copy
arr2[0]="z"
echo ${arr1[@]}                 # a b c (unchanged)
echo ${arr2[@]}                 # z b c
```

### Merging Arrays

```bash
arr1=("a" "b" "c")
arr2=("d" "e" "f")

# Merge arrays
merged=("${arr1[@]}" "${arr2[@]}")
echo ${merged[@]}               # a b c d e f
```

### Sorting Arrays

```bash
numbers=(5 2 8 1 9)

# Sort numerically
IFS=$'\n' sorted=($(sort -n <<<"${numbers[*]}"))
echo ${sorted[@]}              # 1 2 5 8 9

# Sort alphabetically
words=("zebra" "apple" "banana")
IFS=$'\n' sorted=($(sort <<<"${words[*]}"))
echo ${sorted[@]}              # apple banana zebra
```

### Finding Elements

```bash
names=("Alice" "Bob" "Charlie")

# Check if element exists
search="Bob"
if [[ " ${names[@]} " =~ " ${search} " ]]; then
    echo "Found $search"
fi

# Find index of element
for i in "${!names[@]}"; do
    if [ "${names[$i]}" = "Bob" ]; then
        echo "Bob at index $i"
        break
    fi
done
```

### Removing Duplicates

```bash
arr=("a" "b" "a" "c" "b")

# Remove duplicates
declare -A seen
unique=()
for item in "${arr[@]}"; do
    if [ -z "${seen[$item]+x}" ]; then
        seen[$item]=1
        unique+=("$item")
    fi
done
echo ${unique[@]}              # a b c
```

### Reversing Array

```bash
arr=("a" "b" "c" "d")

# Reverse array
reversed=()
for ((i=${#arr[@]}-1; i>=0; i--)); do
    reversed+=("${arr[$i]}")
done
echo ${reversed[@]}            # d c b a
```

---

## Array Best Practices

### Always Quote Array Expansions

```bash
# Good
for item in "${array[@]}"; do
    echo "$item"
done

# Bad (word splitting on spaces)
for item in ${array[@]}; do
    echo $item
done
```

### Use @ for Iteration, * for Single String

```bash
arr=("a b" "c d")

# @ (separate elements)
for item in "${arr[@]}"; do
    echo "$item"                # "a b" then "c d"
done

# * (single string)
echo "${arr[*]}"                # "a b c d"
```

### Check Array Length Before Accessing

```bash
arr=("a" "b" "c")

if [ ${#arr[@]} -gt 0 ]; then
    echo ${arr[0]}
fi
```

---

## Summary of Key Concepts

1. **Indexed Arrays**: `arr=("a" "b" "c")`
2. **Access Elements**: `${arr[0]}`, `${arr[@]}`
3. **Array Length**: `${#arr[@]}`
4. **Add Elements**: `arr+=("new")`
5. **Remove Elements**: `unset arr[index]`
6. **Array Slicing**: `${arr[@]:start:length}`
7. **Iterate**: `for item in "${arr[@]}"`
8. **Associative Arrays**: `declare -A arr`
9. **Key-Value**: `arr[key]="value"`
10. **Iterate Keys**: `for key in "${!arr[@]}"`
