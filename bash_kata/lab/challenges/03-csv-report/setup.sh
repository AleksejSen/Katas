#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
cd "$P" || exit 1

cat > sales.csv <<'EOF'
date,region,product,amount
2024-03-01,north,widget,120.50
2024-03-01,south,widget,80
2024-03-02,north,gadget,300.25

2024-03-02,east,widget,45.00
2024-03-03,south,gizmo,abc
2024-03-03,west,gadget,210
2024-03-04,north,widget
2024-03-04,east,gizmo,99.99
EOF
printf '%s\r\n' 'date,region,product,amount' '2024-03-08,south,widget,500' '2024-03-08,west,gizmo,10.5' '2024-03-09,north,gadget,1,000' > week2.csv
starter report.sh "report.sh [-r REGION] FILE... - see: kata task 3"

give_to_student
