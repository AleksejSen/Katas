// This file must not compile: a FileHandle cannot be copied.
#include "task.hpp"
void f(FileHandle& a) { [[maybe_unused]] FileHandle b = a; }
