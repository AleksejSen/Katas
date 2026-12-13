// This file must not compile: a Token cannot be copied.
#include "task.hpp"
void f(const Token& t) { [[maybe_unused]] Token copy = t; }
