# Kata: Sockets - Brief code, verbose comments
#
# A TCP echo server and client. By default the server runs in a background
# thread so the kata is self-contained. With two terminals:
#
#   Terminal 1:  python3 kata_28_sockets.py server
#   Terminal 2:  python3 kata_28_sockets.py client    (or: nc localhost 8080)
#
# Key concepts:
# - Server: socket -> bind -> listen -> accept -> recv/sendall
# - Client: create_connection -> sendall -> recv
# - Sockets send bytes: str.encode() out, bytes.decode() in
# - recv() returning b"" means the other side closed
# - TCP is a stream with no message boundaries: frame messages, e.g. one per line
# - Port 0 = let the OS pick a free port

import socket
import sys
import threading

HOST, PORT = "127.0.0.1", 8080


def make_server(port: int) -> socket.socket:
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)  # IPv4 + TCP
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)  # Allow quick restart
    sock.bind((HOST, port))
    sock.listen()
    return sock


def serve(sock: socket.socket, clients: int | None = None) -> None:
    served = 0
    while clients is None or served < clients:
        conn, addr = sock.accept()  # Waits for a client
        with conn:
            print(f"  [server] connection from port {addr[1]}")
            # makefile gives line-by-line reading: one line = one message
            with conn.makefile("rb") as lines:
                for line in lines:
                    print(f"  [server] got {line!r}")
                    conn.sendall(b"echo: " + line)
        served += 1


def client(port: int, messages: list[str]) -> None:
    with socket.create_connection((HOST, port)) as sock, sock.makefile("rb") as replies:
        for msg in messages:
            sock.sendall(msg.encode() + b"\n")
            print(f"  [client] reply {replies.readline().decode().strip()!r}")


if __name__ == "__main__":
    print("=== Sockets Kata ===\n")
    mode = sys.argv[1] if len(sys.argv) > 1 else "demo"
    if mode == "server":
        print(f"listening on {HOST}:{PORT} (Ctrl+C to stop)")
        serve(make_server(PORT))
    elif mode == "client":
        client(PORT, ["hello", "from", "client"])
    else:
        with make_server(0) as sock:
            port = sock.getsockname()[1]
            server = threading.Thread(target=serve, args=(sock, 1))
            server.start()
            client(port, ["hello", "sockets"])
        server.join()
