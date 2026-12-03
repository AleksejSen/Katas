#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# The team's server (a bare repository) and the original project it was forked from
new_repo "$STATE/seed"
put app.py "print('app')"; save "Initial commit" app.py
put README.md "# Team app"; save "Add README" README.md
put docs.md "# Docs"; save "Add docs" docs.md
git switch -q -c develop
put dev.txt "next version"; save "Start next version" dev.txt
git switch -q -c old-branch main
put old.txt "old"; save "Old experiment" old.txt
git switch -q main
git clone -q --bare "$STATE/seed" "$P/server.git"
git clone -q --bare "$STATE/seed" "$P/upstream.git"
git -C "$P/server.git" remote remove origin 2>/dev/null || true
git -C "$P/upstream.git" remote remove origin 2>/dev/null || true
cd "$STATE/seed"
git switch -q main
put SECURITY.md "Report issues to security@example.com"; save "Upstream: security policy" SECURITY.md
git push -q "$P/upstream.git" main
rm -rf "$STATE/seed"

# A teammate who pushes to the server when you run this script
cat > "$P/teammate.sh" <<'SH'
#!/usr/bin/env bash
# Simulates your teammate Grace. Each run does the next thing she does.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
step_file=$here/.teammate-step
step=$(cat "$step_file" 2>/dev/null || echo 0)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
g() { git -C "$work/clone" -c user.name="Grace Hopper" -c user.email=grace@example.com "$@"; }
git clone -q "$here/server.git" "$work/clone"
case $step in
    0)
        echo "- read the docs before you start" >> "$work/clone/docs.md"
        g commit -qam "Grace: update docs"
        g push -q origin main
        echo "Grace pushed a commit to main: 'Grace: update docs'" ;;
    1)
        echo "Ada, Grace" > "$work/clone/CONTRIBUTORS"
        g add CONTRIBUTORS && g commit -qm "Grace: add contributors"
        g push -q origin main
        g switch -q -c feature/grace
        echo "grace's work" > "$work/clone/grace.txt"
        g add grace.txt && g commit -qm "Grace: start her feature"
        g push -q origin feature/grace
        echo "Grace pushed 'Grace: add contributors' to main and a new branch feature/grace" ;;
    *)
        echo "Grace has nothing more to push." ;;
esac
echo $((step + 1)) > "$step_file"
SH
chmod 755 "$P/teammate.sh"

give_to_student
