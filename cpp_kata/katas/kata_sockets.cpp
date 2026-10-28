// Kata: Socket Programming - Compact version
// Concepts: TCP sockets, client-server, network programming
// Compile: g++ -std=c++23 kata_sockets.cpp -o kata_sockets

#include <iostream>
#include <string>
#include <cstring>
#include <stdexcept>
#include <utility>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>

class Socket {
public:
    Socket() : fd_(socket(AF_INET, SOCK_STREAM, 0)) {
        if (fd_ < 0) throw std::runtime_error("Socket creation failed");
    }
    
    explicit Socket(int fd) : fd_(fd) {}
    
    ~Socket() { if (fd_ >= 0) close(fd_); }
    
    // Owns the fd: non-copyable (would double-close), movable
    Socket(const Socket&) = delete;
    Socket& operator=(const Socket&) = delete;
    Socket(Socket&& other) noexcept : fd_(std::exchange(other.fd_, -1)) {}
    Socket& operator=(Socket&& other) noexcept {
        if (this != &other) {
            if (fd_ >= 0) close(fd_);
            fd_ = std::exchange(other.fd_, -1);
        }
        return *this;
    }
    
    void bind(const std::string& ip, int port) {
        int opt = 1;  // allow quick restart (avoid "Address already in use")
        if (setsockopt(fd_, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt)) < 0)
            throw std::runtime_error("setsockopt failed");
        
        sockaddr_in addr = make_addr(ip, port);
        if (::bind(fd_, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) < 0)
            throw std::runtime_error("Bind failed");
    }
    
    void listen() {
        if (::listen(fd_, 5) < 0) throw std::runtime_error("Listen failed");
    }
    
    Socket accept() {
        sockaddr_in client{};
        socklen_t len = sizeof(client);
        int fd = ::accept(fd_, reinterpret_cast<sockaddr*>(&client), &len);
        if (fd < 0) throw std::runtime_error("Accept failed");
        return Socket(fd);
    }
    
    void connect(const std::string& ip, int port) {
        sockaddr_in addr = make_addr(ip, port);
        if (::connect(fd_, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) < 0)
            throw std::runtime_error("Connect failed");
    }
    
    void send(const std::string& msg) {
        // send() may write fewer bytes than requested: loop until done
        size_t sent = 0;
        while (sent < msg.size()) {
            ssize_t n = ::send(fd_, msg.data() + sent, msg.size() - sent, 0);
            if (n < 0) throw std::runtime_error("Send failed");
            sent += static_cast<size_t>(n);
        }
    }
    
    std::string recv() {
        char buf[1024];
        ssize_t len = ::recv(fd_, buf, sizeof(buf), 0);
        return len > 0 ? std::string(buf, static_cast<size_t>(len)) : "";
    }
    
private:
    static sockaddr_in make_addr(const std::string& ip, int port) {
        sockaddr_in addr{};
        addr.sin_family = AF_INET;
        addr.sin_port = htons(static_cast<uint16_t>(port));
        if (inet_pton(AF_INET, ip.c_str(), &addr.sin_addr) <= 0)
            throw std::runtime_error("Invalid address: " + ip);
        return addr;
    }
    
    int fd_;
};

int main() {
    std::cout << "Socket Programming Kata\n";
    std::cout << "Choose mode:\n1. Server\n2. Client\nEnter choice: ";
    
    int choice;
    std::cin >> choice;
    
    try {
        if (choice == 1) {
            Socket server;
            server.bind("127.0.0.1", 8080);
            server.listen();
            std::cout << "Server listening on port 8080...\n";
            
            Socket client = server.accept();
            
            client.send("Hello from server!");
            std::cout << "Sent greeting to client\n";
            
        } else if (choice == 2) {
            Socket client;
            client.connect("127.0.0.1", 8080);
            
            std::string response = client.recv();
            std::cout << "Received: " << response << "\n";
        }
    } catch (const std::exception& e) {
        std::cerr << "Error: " << e.what() << "\n";
        return 1;
    }
    
    return 0;
}