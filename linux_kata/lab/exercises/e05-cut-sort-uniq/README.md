# Columns and counting: cut, sort, uniq, tr, paste, column, head, tail, less

**Scenario:** HR exported the staff list as CSV and wants quick answers:
who earns most, how many people per department, the total payroll. No
spreadsheet on the server, only the classic text tools.

Practice files: `~/practice/e05/` · Answers: `~/answers/e05/`

`employees.csv` has a **header line**: `name,dept,city,salary,start`.
Unless a task says otherwise, the header must **not** appear in your answer
(`tail -n +2` skips it).

---

## Tasks

1. Save the **names** (column 1) to `q1`, in file order.
2. Save **name and salary** (columns 1 and 4, still comma-separated) to `q2`.
3. Save the list of **departments**, sorted alphabetically, each one once, to `q3`.
4. Count the **employees per department**, with the largest department
   first. Save the output (`count dept` per line, as `uniq -c` prints it)
   to `q4`.
5. Save the **3 best-paid** employees as `name,salary` lines, highest
   first, to `q5`.
6. Sort the employees by **city**, and within a city by **name**. Save
   the full lines to `q6`.
7. From `/etc/passwd`, save every **username and its login shell**
   (fields 1 and 7, colon-separated) to `q7`.
8. `sizes.txt` lists files with human-readable sizes (`512`, `12K`, `3.5M`,
   `1G`). Sort it **largest first** and save it to `q8`.
9. `versions.txt` holds version numbers. Sort them in **version order**
   (`1.9` before `1.10`) and save the result to `q9`.
10. `words.txt` has one word per line in mixed case. Which word is the
    **most common, ignoring case**? Save the top line of the count
    (`count word`) to `q10`.
11. Save the lines of `dupes.txt` that occur **more than once** (each one
    once, sorted) to `q11`.
12. `ids.txt` has fixed-format codes like `SE-2024-00017-X`. Save the
    distinct **years** (characters 4 to 7), sorted, to `q12`.
13. Create `~/practice/e05/employees.tsv`: the same data as the CSV
    (header included) but **TAB-separated**.
14. Join `first.txt` and `last.txt` **line by line**, separated by a
    space (`Ada Lovelace`). Save the result to `q14`.
15. What is the **total** of all salaries? Save the number to `q15`.
16. Print `employees.csv` (header included) as an **aligned table**, one
    column per field, and save it to `q16`. Spacing does not matter to the
    checker, but look at it on screen: that is how you read a CSV.
17. Save the **header line** followed by the **5 lowest-paid** employees
    (full lines, lowest salary first) to `q17`. The header must stay on top.
18. Who were the **2 most recently hired** employees? Sort by start date and
    take the **last** two lines. Save them as `name,start` (newest last) to `q18`.
19. `servers.csv` has 250 rows and is too wide for one terminal line. View it
    as a table **without line wrapping** in `less`, search (`/`) for the host
    `srv-173` and scroll **right** to its `owner` column. Save the owner's
    name to `q19`.
20. `months.txt` lists backup runs by month name (`Mar`, `Jan`, ...). Sort
    it in **calendar order** and save it to `q20`.
21. Save the distinct **departments**, sorted, on **one line** separated by
    commas (`Engineering,HR,...`) to `q21`.
22. Sort the employees (no header) by **department**, and within a
    department by **salary, highest first**. Save the full lines to `q22`.

When you are done: `kata check e5`. Stuck? `kata hint e5`.
