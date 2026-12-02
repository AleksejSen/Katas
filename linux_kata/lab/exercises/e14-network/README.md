# Networking: addresses, routes, ports, DNS and HTTP

**Scenario:** a developer says "the service on the new box doesn't work".
Before you blame the app, collect the facts: the IP address, the gateway,
the DNS servers, what's listening, whether names resolve. Then talk to the
service yourself with `curl` and `nc`.

Practice files: `~/practice/e14/` · Answers: `~/answers/e14/`

The setup started a service called `kata-web` (run by the user `e14svc`).
It speaks HTTP on one port and sends a plain-text banner on another.
Everything works **without internet access**.

---

## The machine

1. The **IPv4 address** of `eth0`, without the `/prefix` → `q1`.
2. The **default gateway** → `q2`.
3. The **DNS server(s)** this machine uses (IP addresses, one per line) → `q3`.
4. The **MAC address** of `eth0` → `q4`.
5. The **MTU** of `eth0` → `q5`.

## Services

6. On which **TCP ports** does the process `kata-web` listen? One per line,
   sorted → `q6`.
7. Fetch `/secret.txt` from the HTTP port and save the **body** → `q7`.
8. Which **HTTP status code** does `/missing` return? → `q8`.
9. The response to `/` has a header called `X-Kata-Token`. Save its
   **value** → `q9`.
10. Send an HTTP **POST** to `/echo` with the form data `name=student`
    and save the response body → `q10`.
11. Connect to the **other** port with `nc` and save the **banner** line it
    sends → `q11`.
12. Download `/files/data.tar.gz` into `~/practice/e14/`, together with
    `/files/data.tar.gz.sha256`. **Verify** the checksum and save the
    output of the verification to `q12`.
15. Fetch `/docs` and save the **body**. The server answers with a
    **redirect** first: make curl **follow** it → `q15`.
16. Which TCP ports between **9090 and 9100** on `127.0.0.1` are open?
    **Scan the range** with `nc` (one command, no loop) and save the open
    port number(s) → `q16`.

## Names and reachability

13. Which IP address does the name `db.kata.internal` resolve to? → `q13`.
14. Ping `127.0.0.1` with **exactly 3** packets and save the whole output
    → `q14`.

When you are done: `kata check e14`. Stuck? `kata hint e14`.
