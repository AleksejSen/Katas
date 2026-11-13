# Log analysis: who is hammering the server?

**Scenario:** Yesterday afternoon the website was slow and the security team
saw suspicious SSH activity. You have the logs:

- `/var/log/nginx/access.log`: web server access log (≈6500 lines)
- `/var/log/auth.log`: SSH login attempts

There's no fancy tooling on this box. Answer the questions with **command
pipelines** (`grep`, `awk`, `cut`, `sort`, `uniq`, `wc`, `head`...).

Look at the format first: `head -3 /var/log/nginx/access.log`

### Tasks (access.log)

1. **Top 5 client IPs** by number of requests, most requests first.
   One IP per line (IP only, no counts) → `~/answers/04-top-ips.txt`

2. How many **unique** client IPs visited the site?
   → `~/answers/04-unique-ips.txt`

3. Which IP caused the most **404 Not Found** responses? (Probably a
   vulnerability scanner.) → `~/answers/04-404-ip.txt`

4. What is the **most requested URL path**? Ignore the query string:
   `/a?page=2` counts as `/a`. → `~/answers/04-top-url.txt`

5. How many requests arrived between **10:00:00 and 10:59:59**?
   → `~/answers/04-hour10.txt`

6. How many responses were **server errors** (status 500–599)?
   → `~/answers/04-5xx.txt`

### Tasks (auth.log)

7. List every IP with **10 or more failed password attempts**, sorted by the
   number of attempts, most first. One IP per line.
   → `~/answers/04-bruteforce.txt`

Check with:

```bash
kata check 04
```

**Bonus (not checked):** block the brute-forcers. Write a one-liner that
prints an `iptables -A INPUT -s <ip> -j DROP` command for each IP from task 7.
