// This file must not compile: a ScopeGuard cannot be copied.
#include "task.hpp"
void f() {
    ScopeGuard g([] {});
    [[maybe_unused]] auto copy = g;
}
