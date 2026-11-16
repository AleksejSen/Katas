#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
mkdir -p "$P/bin"
cat > "$P/bin/hello-kata" <<'EOF'
#!/usr/bin/env bash
echo "hello from $(dirname "$(readlink -f "$0")")"
EOF
chmod 644 "$P/bin/hello-kata"     # not executable yet: part of the task

cat > "$P/app.env" <<'EOF'
# Application settings, meant to be sourced
BASE_PORT=8000
INSTANCE=3
PORT=$((BASE_PORT + INSTANCE * 41))
APP_NAME="kata-shop"
EOF

give_to_student
