# Linux Kata: Network Commands

**Topics:** Network connectivity, network configuration, remote access

---

## Exercise 1: Network Connectivity

**Problem:**
1. Ping a remote host (e.g., google.com)
2. Ping with only 5 packets
3. Ping with 2 second interval
4. Check if localhost is reachable
5. Test network connectivity to a specific IP

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 2: Network Configuration

**Problem:**
1. Display all network interfaces
2. Display IP addresses
3. Display routing table
4. Check DNS resolution
5. Check network interface statistics

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 3: Network Connections

**Problem:**
1. Display all network connections
2. Display TCP connections only
3. Display listening ports
4. Display connections with process names
5. Find which process is using a specific port

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 4: Downloading Files

**Problem:**
1. Download a file using curl (display output)
2. Download a file using curl and save with specific name
3. Download a file using wget
4. Download a file in background using wget
5. Resume an interrupted download

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 5: SSH and Remote Access

**Problem:**
1. Check if SSH is installed
2. Generate SSH key pair
3. View your SSH public key
4. Test SSH connection (without connecting)
5. Copy SSH key to remote host

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 6: Secure Copy

**Problem:**
1. Copy a file to remote host (simulated)
2. Copy a file from remote host (simulated)
3. Copy directory recursively (simulated)
4. Copy with custom port (simulated)
5. Preserve permissions during copy (simulated)

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 7: Network Troubleshooting

**Problem:**
1. Trace route to a host
2. Check DNS resolution for a domain
3. Check if a port is open
4. Check network latency
5. Check bandwidth (if available)

**Your solution:**

```bash
# Write your commands here
```

---

## Exercise 8: Firewall and Ports

**Problem:**
1. List open ports
2. Check if a specific port is listening
3. Display active network services
4. Check firewall status (if available)
5. View network socket statistics

**Your solution:**

```bash
# Write your commands here
```

---

## Solutions

<details>
<summary>Click to reveal solutions</summary>

### Solution 1
```bash
ping google.com
ping -c 5 google.com
ping -i 2 google.com
ping -c 3 localhost
ping -c 3 8.8.8.8
```

### Solution 2
```bash
ip addr show
ip addr show
ip route show
nslookup google.com
ip -s link show
```

### Solution 3
```bash
ss -tuln
ss -tln
ss -ltn
ss -tulpn
ss -tulpn | grep :80
```

### Solution 4
```bash
curl https://example.com
curl -o output.txt https://example.com
wget https://example.com
wget -b https://example.com
wget -c https://example.com
```

### Solution 5
```bash
which ssh
ssh-keygen -t rsa
cat ~/.ssh/id_rsa.pub
ssh -o ConnectTimeout=5 user@host echo "test"
ssh-copy-id user@host
```

### Solution 6
```bash
scp file.txt user@host:/path/
scp user@host:/path/file.txt .
scp -r dir/ user@host:/path/
scp -P 2222 file.txt user@host:/path/
scp -p file.txt user@host:/path/
```

### Solution 7
```bash
traceroute google.com
nslookup google.com
nc -zv localhost 22
ping -c 5 google.com
# Requires iperf or similar tool
```

### Solution 8
```bash
ss -tuln
ss -tuln | grep :22
systemctl list-units --type=service --state=running
sudo ufw status  # Ubuntu/Debian
ss -s
```

</details>
