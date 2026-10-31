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
#
# THEORY
#
# The network layers
#       application   HTTP, SSH, your own protocol (kata 29)
#       transport     TCP: reliable, ordered byte stream over a connection
#                     UDP: separate datagrams, may be lost or reordered
#       network       IP: addresses and routing between machines
#       link          Ethernet, Wi-Fi
#   The BSD socket API is the operating system's door to the transport layer;
#   Python's socket module is a thin wrapper around those C calls.
#
# Addresses
#   A TCP endpoint is (IP, port). 127.0.0.1 is loopback (this machine only);
#   0.0.0.0 means every interface, reachable from the network. Ports below 1024
#   need root. Port 0 asks the OS for a free "ephemeral" port.
#
# A TCP connection's life
#   connect() makes the kernel do the three-way handshake (SYN, SYN-ACK, ACK).
#   listen() makes a queue of finished handshakes (the backlog); accept() takes
#   one and returns a NEW socket for that client while the listening socket
#   keeps listening. close() sends FIN. The side that closes first keeps the
#   port in TIME_WAIT for a while, which is why a restarted server needs
#   SO_REUSEADDR to bind again.
#
# A stream, not messages
#   send() may send only part of the data (it returns how much); sendall()
#   loops until everything is sent. recv(4096) returns whatever has arrived, up
#   to 4096 bytes: one sendall can arrive as two recvs, two as one. So the
#   protocol needs FRAMING: a delimiter (one message per line, as here), a
#   length prefix (struct.pack("!I", len(data)) + data), or fixed-size records.
#
# Blocking and many clients
#   accept() and recv() block the thread, so this server handles one client at
#   a time. Options: a thread per client (socketserver.ThreadingTCPServer),
#   non-blocking sockets with the selectors module, or asyncio
#   (asyncio.start_server) - all build on the same calls.
#
# Bytes on the wire
#   Sockets carry bytes, so text is encoded on the way out and decoded on the
#   way in (kata 02). Binary numbers go in network byte order, big-endian
#   (kata 20).
#
# UDP in one line
#   socket(AF_INET, SOCK_DGRAM) with sendto()/recvfrom(): no connection, each
#   datagram arrives whole or not at all.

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
