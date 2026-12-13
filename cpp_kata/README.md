# C++ Katas

This directory has C++ exercises. It has two parts:

- `lab/`: the kata lab. Use it to practise modern C++ (C++23). Each task has automatic checks.
- `katas/`: old demo programs. Keep them as a reference. They have no checks.

## Requirements

The lab runs directly on your computer. It does not need Docker or a container.
The exercises only compile and run small programs in `lab/work/`.

You must have:

- `g++` 14 or `clang++` 18
- `bash`
- `cmake` (only for the demo programs in `katas/`)

To make sure that the compiler is installed, run `g++ --version`.

## Kata lab

Run all commands from `lab/`.

```bash
cd lab
./kata list              # show all exercises and their status
./kata start e0          # copy the starter files to work/e00 and show the task
./kata learn e0          # read the guide
cd "$(./kata path e0)"   # go to your files and edit them
./kata check e0          # compile and check your work
./kata hint e0           # show the hints
./kata solution e0       # show the reference solution
```

**Caution:** `./kata reset e0` deletes all your work for e0. Use it only to start again.

You can also use `make` from `cpp_kata/`. Give the command and the exercise number:

```bash
make lab           # show all exercises and their status
make start 8       # the same as: lab/kata start e8
make learn 8
make check 8       # "make check e8" also works
make hint 8
make solution 8
make build 8       # compile your main.cpp: you see all errors and warnings
make run 8         # compile and run your main.cpp
```

### Your own program: main.cpp

Each exercise from e1 has a `main.cpp` in its work directory. The check does
not use it. Use it to try your functions and to see debug prints.

1. Add code or `std::println` lines to `main.cpp`.
2. Run `make run 8`. It compiles with the same flags as the check, then it runs the program.
3. If the build fails, read the full compiler errors. To compile only, run `make build 8`.

A task that is not done yet throws `TODO`. `kata::step` prints the exception and continues.
To print a container, use `kata::str(v)` from `lab/lib/kata_run.hpp`.
If your work directory has no `main.cpp`, `make build` copies a new one.

e0 has no `main.cpp`. Give the file to build: `make run 0 broken.cpp`.

**Caution:** `make reset 8` deletes all your work for e8.

### Procedure for one exercise

1. Start the exercise with `./kata start eN`.
2. Read the task. If you need more information, read the guide with `./kata learn eN`.
3. Edit the files in `work/eNN/`.
4. Check your work with `./kata check eN`.
5. Do steps 3 and 4 again until all lines show `✔`.
6. If you cannot continue, read the hints with `./kata hint eN`.
7. Read the reference solution only as a last step.

### The check

The check compiles your code with `-Wall -Wextra -Werror` and the address and undefined-behaviour sanitizers.
Thus a warning, a memory error or undefined behaviour causes a fail.
Each line shows a task number. `✔` is a pass and `✘` is a fail.

### Useful options

- To use clang, run `CXX=clang++ ./kata check e0`.
- To keep your work in a different directory, set `KATA_WORK`.
- To run `kata` from any directory, add an alias:
  `alias kata=~/Documents/Programming/Katas/cpp_kata/lab/kata`.
- Each work directory has a `compile_flags.txt` file. Thus `clangd` in your editor finds the lab headers.

For the list of exercises and the curriculum, see `lab/README.md`.

## Demo programs

Run these commands from `cpp_kata/`.

```bash
make list                        # show all demo programs
make run NAME=kata_lambdas       # compile and run one program
make build                       # compile all programs (without an exercise number)
make clean                       # delete the build directory
```
