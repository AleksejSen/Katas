// This file must not compile: the Celsius constructor is explicit.
#include "task.hpp"
void f() { [[maybe_unused]] Celsius c = 20.0; }
