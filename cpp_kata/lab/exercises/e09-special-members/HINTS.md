# Hints: special member functions

1. `explicit Buffer(std::size_t n) : size_(n), data_(n ? alloc(n) : nullptr) {}`.
   The destructor: `delete[] data_;`. `delete[]` of `nullptr` does nothing.
2. Allocate in the member initializer list, the same as in task 1. Then copy
   the values in a loop (or with `std::copy_n`).
3. `Buffer tmp(other); swap(*this, tmp); return *this;`. If the copy throws,
   the function stops before `swap`. Thus `*this` does not change. In `swap`,
   call `std::swap` for each member.
4. `std::exchange(other.data_, nullptr)` takes the pointer and sets the old
   one to `nullptr` in one step. Do the same for `size_`.
5. Test `this != &other` first. Then `delete[] data_`, and take the members
   of `other` with `std::exchange`.
6. A parameter `Record&& other` has a name. Thus `other.name` is an lvalue,
   and `name(other.name)` copies. Write `name(std::move(other.name))`.
7. A named variable is an lvalue, also when its type is `T&&`. A `const T`
   cannot bind to `T&&`. Read sections 4 and 5 of `kata learn e9`.
