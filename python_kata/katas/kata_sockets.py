# Kata: Sockets - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+
# - No external dependencies
#
# IMPORTS:
# - socket: BSD socket API (same calls as the C version: socket/bind/listen/accept)
# - socketserver: higher-level threaded TCP server framework
# - threading: run the server in the background
# - sys: command-line mode selection
#
# Basic TCP client/server programming. By default this kata runs an echo
# server in a background thread and talks to it, so it's self-contained.
# Like the C++ kata, you can also run two terminals:
#
#   Terminal 1:  python3 kata_sockets.py server
#   Terminal 2:  python3 kata_sockets.py client
#   (or test with: nc localhost 8080)
#
# Key concepts:
# - socket.socket(AF_INET, SOCK_STREAM): TCP over IPv4
# - Server: bind -> listen -> accept -> recv/sendall -> close
# - Client: connect -> sendall -> recv -> close
# - Sockets are context managers (auto close)
# - SO_REUSEADDR to restart a server quickly
# - TCP is a byte STREAM: recv may return partial messages -> framing
# - socketserver for a threaded server in a few lines
# - Port 0 = "pick any free port"

import socket
import socketserver
import sys
import threading

HOST, PORT = "127.0.0.1", 8080


# === Raw socket server ===
def run_server(sock: socket.socket, max_clients: int | None = None) -> None:
    served = 0
    while max_clients is None or served < max_clients:
        conn, addr = sock.accept()  # Blocks until a client connects
        with conn:  # Closes the client socket on exit
            print(f"  [server] connection from {addr[0]}:{addr[1]}")
            while data := conn.recv(1024):  # b'' means the client closed
                print(f"  [server] received {data!r}")
                conn.sendall(b"echo: " + data)  # sendall loops until everything is sent
        served += 1


def make_server_socket(port: int) -> socket.socket:
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    # Allow re-binding right after a restart (avoids "Address already in use")
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    sock.bind((HOST, port))
    sock.listen()  # Mark as passive socket with a backlog queue
    return sock


# === Client ===
def run_client(port: int, messages: list[str]) -> None:
    # create_connection resolves the host and handles IPv4/IPv6
    with socket.create_connection((HOST, port), timeout=5) as sock:
        for msg in messages:
            sock.sendall(msg.encode())  # Sockets send bytes, not str
            reply = sock.recv(1024)
            print(f"  [client] reply {reply.decode()!r}")


# === Message framing ===
# TCP has no message boundaries. A common fix: newline-delimited messages,
# read via a file-like wrapper that buffers for you.
class LineEchoHandler(socketserver.StreamRequestHandler):
    def handle(self) -> None:
        for line in self.rfile:  # Reads full lines, however the bytes arrived
            self.wfile.write(line.upper())


def framing_demo() -> None:
    # ThreadingTCPServer: one thread per client; port 0 picks a free port
    with socketserver.ThreadingTCPServer((HOST, 0), LineEchoHandler) as server:
        port = server.server_address[1]
        threading.Thread(target=server.serve_forever, daemon=True).start()
        with socket.create_connection((HOST, port)) as sock:
            # Two messages in one send, and one message split over two sends
            sock.sendall(b"first\nsec")
            sock.sendall(b"ond\n")
            sock.shutdown(socket.SHUT_WR)  # Tell server we're done writing
            with sock.makefile("rb") as reader:
                print(f"  [framing] lines received: {[line.strip() for line in reader]}")
        server.shutdown()


def main() -> None:
    print("=== Sockets Kata ===\n")
    mode = sys.argv[1] if len(sys.argv) > 1 else "demo"

    if mode == "server":
        with make_server_socket(PORT) as sock:
            print(f"Listening on {HOST}:{PORT} (Ctrl+C to stop)")
            try:
                run_server(sock)
            except KeyboardInterrupt:
                print("\nbye")
        return
    if mode == "client":
        run_client(PORT, ["hello", "from", "client"])
        return

    print("--- Raw socket echo (server in background thread) ---")
    with make_server_socket(0) as sock:
        port = sock.getsockname()[1]
        print(f"  [server] listening on port {port}")
        server = threading.Thread(target=run_server, args=(sock, 1))
        server.start()
        run_client(port, ["hello", "sockets"])
        server.join()
    print()

    print("--- Framing with socketserver ---")
    framing_demo()
    print()

    print("--- Name resolution ---")
    print(f"  hostname: {socket.gethostname()}")
    print(f"  localhost -> {socket.gethostbyname('localhost')}")
    print(f"  port for 'https': {socket.getservbyname('https')}")


if __name__ == "__main__":
    main()
