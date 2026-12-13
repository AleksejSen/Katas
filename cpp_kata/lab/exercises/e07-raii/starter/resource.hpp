// e07: a C-style API for a resource (like a socket or a database handle).
// Do not change this file. The tests use live_resources() to find leaks.
#pragma once

struct Resource {
    int id;
};

// The number of resources that are acquired and not released yet
inline int& live_resources() {
    static int n = 0;
    return n;
}

// Returns nullptr if id < 0 (the acquire failed)
inline Resource* res_acquire(int id) {
    if (id < 0) return nullptr;
    ++live_resources();
    return new Resource{id};
}

// Release a resource. Each acquired resource must be released one time.
inline void res_release(Resource* r) {
    if (!r) return;
    --live_resources();
    delete r;
}
