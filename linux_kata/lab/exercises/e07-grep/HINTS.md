# Hints: grep

1. `grep ERROR server.log`
2. `-i` and `-c`
3. `grep -vE 'INFO|DEBUG'`
4. `-n`
5. `-w`
6. `-o` with an extended regex: four groups of 1-3 digits separated by
   literal dots. `([0-9]{1,3}\.){3}[0-9]{1,3}`. Then `sort -u`.
7. `-A 3`
8. `-F` makes every character literal. Without it, `[cache.*]` is a
   character class.
9. `grep -vE '^\s*(#|$)' nginx.conf`. `\s*` allows indentation.
10. `grep -oE '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[a-z]{2,}'`. Note that
    one line can contain two addresses.
11. `grep -rl TODO src | sort`
12. `grep -rni --include='*.py' password src`
13. A combined log line looks like `... "GET /x HTTP/1.1" 503 1234 ...`.
    Match the quote, a space, `5`, two digits, then a space.
14. `grep -rl cloud-vm-01 /etc 2>/dev/null | sort`
