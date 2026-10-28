# Bash Reference Documentation

This directory contains comprehensive reference documentation for all bash concepts covered in the kata exercises.

## Reference Files

### Core Concepts

1. **[00_bash_basics.md](00_bash_basics.md)** - Basic commands, file operations, navigation, wildcards, command chaining
2. **[01_variables.md](01_variables.md)** - Variables, environment variables, string manipulation, command substitution, arithmetic
3. **[02_loops.md](02_loops.md)** - For loops, while loops, until loops, loop control (break, continue)
4. **[03_conditionals.md](03_conditionals.md)** - If statements, case statements, comparison operators, file tests, logical operators
5. **[04_functions.md](04_functions.md)** - Function definition, parameters, return values, variable scope, function libraries
6. **[05_arrays.md](05_arrays.md)** - Indexed arrays, associative arrays, array operations, iteration
7. **[06_file_operations.md](06_file_operations.md)** - File I/O, redirection, pipes, here documents, file descriptors
8. **[07_text_processing.md](07_text_processing.md)** - grep, sed, awk, cut, sort, uniq, tr, combining tools
9. **[08_process_management.md](08_process_management.md)** - Background processes, signals, job control, wait, exit status, traps
10. **[09_advanced.md](09_advanced.md)** - Script options, argument parsing, debugging, best practices, performance, security

## How to Use This Reference

### Before Starting an Exercise

1. Identify which reference file corresponds to the exercise
2. Read the relevant sections to understand the concepts
3. Review the examples to see how commands work
4. Use the reference as a cheat sheet while solving exercises

### Mapping Reference to Exercises

| Exercise | Reference File |
|----------|----------------|
| 01_basics.md | 00_bash_basics.md |
| 02_variables.md | 01_variables.md |
| 03_loops.md | 02_loops.md |
| 04_conditionals.md | 03_conditionals.md |
| 05_functions.md | 04_functions.md |
| 06_arrays.md | 05_arrays.md |
| 07_file_operations.md | 06_file_operations.md |
| 08_text_processing.md | 07_text_processing.md |
| 09_process_management.md | 08_process_management.md |
| 10_advanced.md | 09_advanced.md |

## Reference Structure

Each reference file follows a consistent structure:

- **Table of Contents** - Quick navigation to topics
- **Detailed Explanations** - In-depth coverage of concepts
- **Code Examples** - Practical examples for each concept
- **Common Patterns** - Reusable patterns and best practices
- **Summary** - Key concepts at a glance

## Quick Reference

### File Operations
- `cd`, `pwd`, `ls` - Navigation
- `cp`, `mv`, `rm` - File management
- `mkdir`, `rmdir` - Directory management
- `cat`, `head`, `tail` - File viewing

### Variables
- `var="value"` - Assignment
- `$var` or `${var}` - Access
- `export VAR` - Environment variable
- `$(command)` - Command substitution

### Loops
- `for item in list; do ... done` - For loop
- `while condition; do ... done` - While loop
- `break` - Exit loop
- `continue` - Skip iteration

### Conditionals
- `if condition; then ... fi` - If statement
- `[[ condition ]]` - Modern test
- `[ condition ]` - Traditional test
- `case pattern in ... esac` - Case statement

### Text Processing
- `grep pattern file` - Search
- `sed 's/old/new/' file` - Replace
- `awk '{print $1}' file` - Extract fields
- `sort`, `uniq` - Sort and filter

## Learning Path

1. **Start with Basics** - Begin with `00_bash_basics.md`
2. **Progress Sequentially** - Move through references in order
3. **Practice with Katas** - Apply knowledge with corresponding exercises
4. **Review as Needed** - Reference these docs when stuck
5. **Build on Knowledge** - Each concept builds on previous ones

## Tips for Effective Learning

- **Read the examples** - Try them in your terminal
- **Modify examples** - Change values to see different results
- **Combine concepts** - Use multiple techniques together
- **Reference while coding** - Keep docs open while solving exercises
- **Take notes** - Write down your own examples

## Additional Resources

- [Bash Manual](https://www.gnu.org/software/bash/manual/)
- [Bash Guide for Beginners](https://tldp.org/LDP/Bash-Beginners-Guide/html/)
- [Advanced Bash-Scripting Guide](https://tldp.org/LDP/abs/html/)
- [ShellCheck](https://www.shellcheck.net/) - Script linting tool

## Contributing

If you find errors or want to add examples, feel free to update these reference documents. They are meant to be living documents that grow with your learning.
