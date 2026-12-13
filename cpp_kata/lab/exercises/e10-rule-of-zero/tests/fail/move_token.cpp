// This file must not compile: a Token cannot be moved.
#include "task.hpp"
#include <utility>
void f(Token& t) { [[maybe_unused]] Token moved = std::move(t); }
