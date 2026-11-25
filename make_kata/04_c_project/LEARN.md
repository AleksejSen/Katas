# Learn: A Real C Project Makefile

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Make guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Compile and link are separate steps:** each `.c` becomes a `.o` (compile), all `.o` files become the program (link). Changing one source recompiles one object and relinks; that is what makes Make faster than `gcc *.c`.
- **Pattern rule:** `$(BUILD)/%.o: src/%.c` is one rule for every object. `$<` is the source, `$@` the object.
- **Conventional variables:** `CC` (compiler), `CPPFLAGS` (preprocessor: `-I`, `-D`, `-MMD`), `CFLAGS` (C compiler flags), `LDFLAGS` (linker flags like `-L`), `LDLIBS` (libraries like `-lm`, at the end of the link line because the linker resolves left to right). The built-in implicit rules use the same names.
- **Header dependencies:** no rule says that `main.o` depends on `util.h`. `-MMD` makes gcc write `build/debug/main.d` (`build/debug/main.o: src/main.c include/util.h`) as a side effect of compiling. `-include $(DEPS)` reads those files on the next run. The `-` ignores them before the first build, when they don't exist yet, which is fine because then everything is built anyway.
- **`-MP`:** adds an empty rule for every header. Without it, deleting or renaming a header gives `No rule to make target 'include/util.h'` until you `make clean`.
- **Out-of-source build:** all output goes to `build/$(MODE)/`. `clean` is one `rm -rf build`, the source tree stays clean, and debug and release objects never mix.
- **Order-only prerequisites (`| dir`):** the directory must exist before compiling, but its timestamp changes every time a file is added to it. As a normal prerequisite that would rebuild every object; after `|` only its existence counts.
- **`.DELETE_ON_ERROR:`:** if a recipe fails after creating its target (a half-written `.o`), Make deletes it. Otherwise the broken file would look up to date next time.

## Commands

### `gcc -MMD -MP`

```bash
cat build/debug/main.d
```

```
build/debug/main.o: src/main.c include/util.h
include/util.h:
```

The second line is the empty rule `-MP` adds.

### `make -j`

Runs independent recipes in parallel. With correct dependencies the result is the same as a serial build, just faster. `make -j$(nproc)` uses all cores.

### `make --trace`

Explains each rebuild:

```
Makefile:63: update target 'build/debug/util.o' due to: src/util.c
```

### `make -p -f /dev/null`

The built-in rules. This project doesn't need them (its own rules are more specific), and `make -r` turns them off.

## Real-world use

- This Makefile, with `find` instead of `wildcard` for nested `src/` directories, is enough for many small and medium C/C++ projects. The makefiletutorial.com cookbook is the same design for C and C++ together (objects named `build/src/x.cpp.o`).
- For C++ use `CXX` and `CXXFLAGS`, and link with `$(CXX)` so the C++ standard library is linked in.
- Bigger projects usually move to CMake or Meson, which generate Makefiles (or Ninja files) that do exactly this: per-object rules, compiler-generated `.d` files, build directories.
- `PREFIX` and `DESTDIR` in `install` are what Linux distributions expect: `make install DESTDIR=$pkgdir PREFIX=/usr` installs into a staging directory for packaging.
