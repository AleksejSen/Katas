#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
S=/srv/e23
can()    { sudo -n -l -U "$1" "${@:2}" &>/dev/null; }          # can <user> [-u runas] cmd...
nopass() { sudo -l -U "$1" 2>/dev/null | grep -q "NOPASSWD: .*$2"; }

visudo -c &>/dev/null && pass "sudoers files are valid (visudo -c)" || fail "sudoers files are valid (visudo -c)"
# 1
can alice /usr/bin/systemctl restart kata-web && pass "1 alice may restart kata-web" || fail "1 alice may restart kata-web"
nopass alice '/usr/bin/systemctl restart kata-web' && pass "1 ... without a password" || fail "1 ... without a password"
can alice /usr/bin/systemctl stop kata-web && fail "1 alice may NOT stop kata-web" || pass "1 alice may not do anything else"
grep -qsE '^\s*%ops\s' /etc/sudoers.d/ops && pass "1 rule is for the group %ops in /etc/sudoers.d/ops" || fail "1 rule is for the group %ops in /etc/sudoers.d/ops"
[[ $(stat -c %a /etc/sudoers.d/ops 2>/dev/null) == 440 ]] && pass "1 /etc/sudoers.d/ops is 440" || fail "1 /etc/sudoers.d/ops is 440"
# 2
can bob -u www-data /usr/bin/id && pass "2 bob may run commands as www-data" || fail "2 bob may run commands as www-data"
can bob -u root /usr/bin/id && fail "2 bob may NOT run commands as root" || pass "2 bob may not run commands as root"
# 3-4
check_cmd q3 '/usr/bin/less /var/log/syslog'                                  "3 carol's sudo commands"
can carol /usr/bin/tail /var/log/syslog && pass "4 carol may still tail logs" || fail "4 carol may still tail logs"
can carol /usr/bin/less /var/log/syslog && fail "4 the less rule is gone" || pass "4 the less rule is gone"

# 5-6: ACLs
acl=$(getfacl -p $S/reports 2>/dev/null)
grep -qx 'user:bob:r-x' <<< "$acl" && pass "5 bob has r-x on reports/" || fail "5 bob has r-x on reports/"
grep -qx 'default:user:bob:r--\|default:user:bob:r-x' <<< "$acl" && pass "5 default ACL for bob on reports/" || fail "5 default ACL for bob on reports/"
okf=0; for f in $S/reports/*.txt; do getfacl -p "$f" 2>/dev/null | grep -q '^user:bob:r' && okf=$((okf + 1)); done
[[ $okf == 3 ]] && pass "5 bob can read the existing reports" || fail "5 bob can read the existing reports ($okf of 3)"
sudo -u bob cat $S/reports/jan.txt &>/dev/null && pass "5 bob really can read jan.txt" || fail "5 bob really can read jan.txt"
[[ $(stat -c %a $S/reports) == 750 ]] && pass "5 classic mode of reports/ unchanged" || fail "5 classic mode of reports/ unchanged (750)"
check_output q6 'r--'                                                          "6 alice's effective permission"

# 7: umask
check_output q7 027                                                            "7 umask for 640/750"
grep -qE '^\s*umask\s+0?027\s*$' /home/student/.bashrc && pass "7 umask 027 in ~/.bashrc" || fail "7 umask 027 in ~/.bashrc"

# 8-9: attributes
[[ $(cat $S/motd.txt 2>/dev/null) == "maintenance tonight" ]] && pass "8 motd.txt changed" || fail "8 motd.txt says 'maintenance tonight'"
check_cmd q8 '^\s*i\s*$|immutable'                                             "8 what blocked the change"
[[ $(lsattr -d $S/audit.log 2>/dev/null | cut -c1-22) == *a* ]] && pass "9 audit.log is append-only" || fail "9 audit.log is append-only"

# 10-12: capabilities and setuid
F=/usr/local/bin/kata-ping
[[ $(getcap $F 2>/dev/null) == *cap_net_raw*ep* || $(getcap $F 2>/dev/null) == *cap_net_raw=ep* ]] && pass "10 kata-ping has cap_net_raw" || fail "10 kata-ping has cap_net_raw=ep"
[[ ! -u $F ]] && pass "10 kata-ping is not setuid" || fail "10 kata-ping is not setuid"
sudo -u student $F -c1 -W1 127.0.0.1 &>/dev/null && pass "10 student can run kata-ping" || fail "10 student can run kata-ping"
check_output q11 "$(getcap -r /usr 2>/dev/null | awk '{print $1}' | sort)"     "11 files with capabilities under /usr"
check_output q12 /usr/local/bin/kata-find                                      "12 the setuid file in /usr/local"
[[ -e /usr/local/bin/kata-find && ! -u /usr/local/bin/kata-find ]] && pass "12 setuid bit removed" || fail "12 setuid bit removed (keep the file)"
# 13-14: shared directory
[[ -f $S/shared/old.txt && -z $(getfacl -cp $S/shared/old.txt 2>/dev/null | grep -E '^(user|group):[^:]+:|^mask') ]] \
    && pass "13 old.txt has no ACL entries left" || fail "13 old.txt has no ACL entries left (getfacl shows only owner/group/other)"
[[ $(stat -c %G $S/shared) == ops ]] && pass "14 shared/ belongs to group ops" || fail "14 shared/ belongs to group ops"
[[ -g $S/shared ]] && pass "14 setgid bit on shared/" || fail "14 setgid bit on shared/ (new files inherit the group)"

finish
