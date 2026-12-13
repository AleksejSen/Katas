// This file must not compile: a Socket cannot be copied.
#include "task.hpp"
void f(const Socket& s) { [[maybe_unused]] Socket copy = s; }
