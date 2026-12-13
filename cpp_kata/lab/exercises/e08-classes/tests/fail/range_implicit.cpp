// This file must not compile: Range(hi) is explicit.
#include "task.hpp"
bool inside(const Range& r) { return r.contains(1.0); }
bool g() { return inside(5.0); }
