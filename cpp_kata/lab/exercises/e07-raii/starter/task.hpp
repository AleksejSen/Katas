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
    FileHandle(const std::string& /*path*/, const char* /*mode*/) {
        throw std::logic_error("TODO: task 1");
    }
    ~FileHandle() {
        // TODO: task 1
    }

    // [task 2] A FileHandle is move-only. A moved-from handle has no file,
    //          and its destructor does nothing. Move assignment closes the old file.
    // TODO: task 2

    // [task 3] Write the text. If std::fwrite writes less, throw std::runtime_error.
    void write(std::string_view /*text*/) {
        throw std::logic_error("TODO: task 3");
    }

    // [end]
    std::FILE* get() const { return f_; }
    explicit operator bool() const { return f_ != nullptr; }

private:
    std::FILE* f_ = nullptr;
};

// [task 3] The full text of a file. Use a FileHandle.
inline std::string read_file(const std::string& /*path*/) {
    throw std::logic_error("TODO: task 3");
}

// [task 4] ScopeGuard calls f in its destructor, unless dismiss() was called.
//          It is move-only. A moved-from guard does not call f.
template <typename F>
class ScopeGuard {
public:
    explicit ScopeGuard(F /*f*/) { throw std::logic_error("TODO: task 4"); }
    void dismiss() noexcept {}
};

// [task 5] A unique_ptr that calls res_release. make_resource throws
//          std::runtime_error if res_acquire returns nullptr.
struct ResourceDeleter {
    void operator()(Resource* /*r*/) const noexcept {
        // TODO: task 5
    }
};
using ResourcePtr = std::unique_ptr<Resource, ResourceDeleter>;

inline ResourcePtr make_resource(int /*id*/) {
    throw std::logic_error("TODO: task 5");
}

// [task 6] Acquire a resource for each id. If one acquire fails, release all
//          resources that you acquired, and throw. Rule: no try/catch.
inline std::vector<ResourcePtr> acquire_all(const std::vector<int>& /*ids*/) {
    throw std::logic_error("TODO: task 6");
}

// [task 7] Transaction: push() adds values to data. If the transaction is
//          destroyed before commit(), it removes the values that it added.
//          Rule: no try/catch.
class Transaction {
public:
    explicit Transaction(std::vector<int>& /*data*/) { throw std::logic_error("TODO: task 7"); }
    void push(int /*x*/) {}
    void commit() noexcept {}
};

// [task 8] Add each value to data with a Transaction. A negative value is an
//          error: throw std::invalid_argument, and data does not change.
//          Rule: no try/catch.
inline void add_all(std::vector<int>& /*data*/, const std::vector<int>& /*values*/) {
    throw std::logic_error("TODO: task 8");
}
