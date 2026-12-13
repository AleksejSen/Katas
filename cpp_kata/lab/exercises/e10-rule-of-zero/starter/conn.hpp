// e10: a C-style API for a network connection.
// Do not change this file. The tests use live_conns() to find leaks.
#pragma once

struct Conn {
    int port;
};

// The number of connections that are open now
inline int& live_conns() {
    static int n = 0;
    return n;
}

inline Conn* conn_open(int port) {
    ++live_conns();
    return new Conn{port};
}

// Close a connection. Each open connection must be closed one time.
inline void conn_close(Conn* c) {
    if (!c) return;
    --live_conns();
    delete c;
}
