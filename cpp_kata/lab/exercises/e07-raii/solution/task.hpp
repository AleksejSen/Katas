// e07: RAII. All tasks are in this file. Do not change the public interface.
#pragma once

#include <cstdio>
#include <memory>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "resource.hpp"

class FileHandle {
public:
    // [task 1] Open the file with std::fopen. If it fails, throw std::runtime_error.
    //          The destructor closes the file (if there is one).
    FileHandle(const std::string& path, const char* mode) : f_(std::fopen(path.c_str(), mode)) {
        if (!f_) throw std::runtime_error("cannot open " + path);
    }
    ~FileHandle() {
        if (f_) std::fclose(f_);
    }

    // [task 2] A FileHandle is move-only. A moved-from handle has no file,
    //          and its destructor does nothing. Move assignment closes the old file.
    FileHandle(const FileHandle&) = delete;
    FileHandle& operator=(const FileHandle&) = delete;
    FileHandle(FileHandle&& other) noexcept : f_(std::exchange(other.f_, nullptr)) {}
    FileHandle& operator=(FileHandle&& other) noexcept {
        if (this != &other) {
            if (f_) std::fclose(f_);
            f_ = std::exchange(other.f_, nullptr);
        }
        return *this;
    }

    // [task 3] Write the text. If std::fwrite writes less, throw std::runtime_error.
    void write(std::string_view text) {
        if (std::fwrite(text.data(), 1, text.size(), f_) != text.size())
            throw std::runtime_error("write failed");
    }

    // [end]
    std::FILE* get() const { return f_; }
    explicit operator bool() const { return f_ != nullptr; }

private:
    std::FILE* f_ = nullptr;
};

// [task 3] The full text of a file. Use a FileHandle.
inline std::string read_file(const std::string& path) {
    FileHandle f(path, "rb");
    std::string out;
    char buf[256];
    std::size_t n;
    while ((n = std::fread(buf, 1, sizeof buf, f.get())) > 0) out.append(buf, n);
    return out;
}

// [task 4] ScopeGuard calls f in its destructor, unless dismiss() was called.
//          It is move-only. A moved-from guard does not call f.
template <typename F>
class ScopeGuard {
public:
    explicit ScopeGuard(F f) : f_(std::move(f)) {}
    ~ScopeGuard() {
        if (active_) f_();
    }
    ScopeGuard(const ScopeGuard&) = delete;
    ScopeGuard& operator=(const ScopeGuard&) = delete;
    ScopeGuard(ScopeGuard&& other) noexcept
        : f_(std::move(other.f_)), active_(std::exchange(other.active_, false)) {}
    ScopeGuard& operator=(ScopeGuard&&) = delete;

    void dismiss() noexcept { active_ = false; }

private:
    F f_;
    bool active_ = true;
};

// [task 5] A unique_ptr that calls res_release. make_resource throws
//          std::runtime_error if res_acquire returns nullptr.
struct ResourceDeleter {
    void operator()(Resource* r) const noexcept { res_release(r); }
};
using ResourcePtr = std::unique_ptr<Resource, ResourceDeleter>;

inline ResourcePtr make_resource(int id) {
    ResourcePtr p(res_acquire(id));
    if (!p) throw std::runtime_error("acquire failed");
    return p;
}

// [task 6] Acquire a resource for each id. If one acquire fails, release all
//          resources that you acquired, and throw. Rule: no try/catch.
inline std::vector<ResourcePtr> acquire_all(const std::vector<int>& ids) {
    std::vector<ResourcePtr> out;
    out.reserve(ids.size());
    for (int id : ids) out.push_back(make_resource(id));
    return out;
}

// [task 7] Transaction: push() adds values to data. If the transaction is
//          destroyed before commit(), it removes the values that it added.
//          Rule: no try/catch.
class Transaction {
public:
    explicit Transaction(std::vector<int>& data) : data_(data), start_(data.size()) {}
    ~Transaction() {
        if (!committed_) data_.resize(start_);
    }
    Transaction(const Transaction&) = delete;
    Transaction& operator=(const Transaction&) = delete;

    void push(int x) { data_.push_back(x); }
    void commit() noexcept { committed_ = true; }

private:
    std::vector<int>& data_;
    std::size_t start_;
    bool committed_ = false;
};

// [task 8] Add each value to data with a Transaction. A negative value is an
//          error: throw std::invalid_argument, and data does not change.
//          Rule: no try/catch.
inline void add_all(std::vector<int>& data, const std::vector<int>& values) {
    Transaction tx(data);
    for (int v : values) {
        if (v < 0) throw std::invalid_argument("negative value");
        tx.push(v);
    }
    tx.commit();
}
