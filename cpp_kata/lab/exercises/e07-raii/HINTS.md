# Hints: RAII

1. Set `f_` in the member initializer list: `f_(std::fopen(path.c_str(), mode))`.
   Then test it in the body. The destructor: `if (f_) std::fclose(f_);`.
2. `FileHandle(const FileHandle&) = delete;` and the same for `operator=`.
   The move constructor takes the pointer: `f_(std::exchange(other.f_, nullptr))`.
   Move assignment: test `this != &other`, close your own file, then take the
   other pointer. Mark both `noexcept`.
3. `std::fwrite(text.data(), 1, text.size(), f_)` returns the number of bytes
   that it wrote. For `read_file`: open with `"rb"`, then call `std::fread`
   into a buffer until it returns 0.
4. Store `F f_` and `bool active_ = true`. The destructor calls `f_()` only
   if `active_`. The move constructor sets `other.active_` to `false`.
   You can delete move assignment: the tests do not use it.
5. `void operator()(Resource* r) const noexcept { res_release(r); }`. In
   `make_resource`, put the pointer in a `ResourcePtr` first. Then test it.
6. Push each `make_resource(id)` into a `std::vector<ResourcePtr>`. If one
   throws, the vector is destroyed, and each `ResourcePtr` releases its
   resource.
7. Store a reference to the vector, its size at the start, and a `committed_`
   flag. The destructor calls `data_.resize(start_)` if not committed.
8. Make a `Transaction`. Throw when you find a negative value. Call
   `commit()` only at the end.
