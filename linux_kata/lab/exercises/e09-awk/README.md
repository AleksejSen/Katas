# awk: columns, filters, sums and reports

**Scenario:** management wants numbers *now*: revenue per region, the
biggest order, top clients in the web log. You have CSV files, `ps`-style
output and logs, and `awk`, a small programming language built for exactly
this.

Practice files: `~/practice/e09/` · Answers: `~/answers/e09/`

`sales.csv` columns: `date,region,product,qty,price` (with a header line).
A few lines are broken (task 6). They are not sales: skip them with
`NF == 5` wherever they would change the answer.

---

## Tasks

All files are in `~/practice/e09/`.

1. From `/etc/passwd`, print `username uid` (space-separated) for every
   **human** account: UID from 1000 up to, but not including, 65534 →
   `q1`.
2. `processes.txt` is a saved `ps aux`. Print `PID COMMAND` (fields 2
   and 11) for every process using **more than 10% CPU** (field 3). Skip
   the header → `q2`.
3. The **total revenue** in `sales.csv` (sum of `qty * price`, header
   skipped) → `q3`.
4. Revenue **per region**, as `region total` lines, sorted by region name →
   `q4`.
5. The **average price** over all sales, with exactly 2 decimals
   (`printf "%.2f"`) → `q5`.
6. `sales.csv` has a few **broken lines** that don't have 5 fields. Print
   them as `LINENUMBER: line` (for example `7: 2024-05-03,North,widget`) → `q6`.
7. The sale with the **highest qty**: print `product qty` → `q7`.
8. For region **North** only, print `product qty` for each sale, in file
   order → `q8`.
9. Print each **product name once**, in the order it **first appears**, not
   sorted. Use awk's "seen" idiom → `q9`.
10. In `access.log` (field 1 = client IP): the **top 3 IPs** by number of
    requests, as `ip count`, highest first → `q10`.
11. The **total bytes** sent in `access.log` (field 10) → `q11`.
12. Print `sales.csv` **without the header**, with the region (field 2) in
    **UPPER CASE**, still comma-separated → `q12`.
13. From `/etc/passwd`, print `user:home` for every user whose shell is
    exactly `/bin/bash` → `q13`.
14. `config.ini` has several sections. Print the value of `port` from the
    **`[database]`** section only → `q14`.
15. Pass a **limit** into awk with `-v limit=20` and print `product qty` for
    every sale whose qty is **greater than** the limit, in file order →
    `q15`. (In a script the limit would come from a shell variable:
    `-v limit="$LIMIT"`.)
16. From `processes.txt`, the **total memory (RSS, field 6) per user**, as
    `user total` lines, sorted by user name → `q16`.
17. `hosts.tsv` is **TAB-separated**, and its description field contains
    spaces. Print the description (field 3) of every host → `q17`.

When you are done: `kata check e9`. Stuck? `kata hint e9`.
