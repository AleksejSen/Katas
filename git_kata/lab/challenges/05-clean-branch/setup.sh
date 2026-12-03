#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/app"
put app.py "print('app')"; save "Initial commit" app.py
put data.py "def load(): return [3, 1, 2]"; save "Add data loader" data.py
git remote add origin "$P/server.git"
git push -q -u origin main

git switch -q -c feature/report
put report.py "def report(rows):" "    return len(rows)"; save "wip" report.py
put report.py "def report(rows):" "    '''Summarise the rows.'''" "    return {'count': len(rows), 'toal': sum(rows)}"; save "Add report generator" report.py
put report.py "def report(rows):" "    '''Summarise the rows.'''" "    print('DEBUG', rows)" "    return {'count': len(rows), 'toal': sum(rows)}"; save "debug print" report.py
put test_report.py "from report import report" "assert report([1, 2])['count'] == 2"; save "Add tests" test_report.py
git switch -q main
put data.py "def load(): return sorted([3, 1, 2])"; save "Sort loaded data" data.py
git switch -q feature/report
tick; git merge -q --no-edit main
put report.py "def report(rows):" "    '''Summarise the rows.'''" "    print('DEBUG', rows)" "    return {'count': len(rows), 'total': sum(rows)}"; save "oops typo" report.py
put report.py "def report(rows):" "    '''Summarise the rows.'''" "    return {'count': len(rows), 'total': sum(rows)}"; save "remove debug print" report.py
put report.py "def report(rows):" "    '''Summarise the rows: count and total.'''" "    return {'count': len(rows), 'total': sum(rows)}"
put test_report.py "from report import report" "assert report([1, 2])['count'] == 2" "assert report([1, 2])['total'] == 3"
save "address review" report.py test_report.py
git push -q -u origin feature/report
git show HEAD:report.py > "$STATE/report"; git show HEAD:test_report.py > "$STATE/test"
git switch -q main
put log.py "def log(msg): print(msg)"; save "Add logging" log.py
git push -q origin main
git rev-parse main > "$STATE/main"
git switch -q feature/report

give_to_student
