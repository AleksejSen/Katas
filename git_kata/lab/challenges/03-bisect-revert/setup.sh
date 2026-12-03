#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/pricing"
good='        return amount * 0.80'
bad='        return amount * 0.98'
write_price() {   # write_price <summer-line> [broken]
    {
        echo 'RATES = {"WINTER": 0.90}'
        echo ''
        echo ''
        echo 'def final_price(amount, code=None):'
        echo '    """Price after applying a discount code."""'
        echo '    if code == "SUMMER":'
        echo "$1"
        echo '    if code in RATES:'
        [[ ${2:-} == broken ]] && echo '        return amount * RATES[code' || echo '        return amount * RATES[code]'
        echo '    return amount'
    } > price.py
}
write_price "$good"
put README.md "# Pricing"
save "Pricing service 3.0" price.py README.md
tick; git tag -a v3.0 -m "Version 3.0"

areas=(docs ci logging metrics api ui tests deploy)
mkdir -p notes
for i in $(seq 1 120); do
    msg="Update ${areas[i % 8]} (#$((1000 + i)))"
    case $i in
        75) write_price "$good" broken; git add price.py; msg="Refactor rate lookup (#1075)" ;;
        76) write_price "$good"; git add price.py; msg="Fix syntax error (#1076)" ;;
        83) write_price "$bad"; git add price.py; msg="Tidy discount code (#1083)" ;;
        *)  echo "change $i" >> "notes/${areas[i % 8]}.md"; git add notes ;;
    esac
    commit "$msg"
    (( i == 83 )) && git rev-parse HEAD > "$STATE/bad"
done
git rev-parse HEAD > "$STATE/top"
git remote add origin "$P/server.git"
git push -q -u origin main --tags

give_to_student
