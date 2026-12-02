#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_output q1  "$(ip -4 -o addr show eth0 | awk '{print $4}' | cut -d/ -f1)"  "1 IPv4 address of eth0"
check_output q2  "$(ip route | awk '/^default/ {print $3}')"                     "2 default gateway"
check_output q3  "$(awk '/^nameserver/ {print $2}' /etc/resolv.conf)"           "3 DNS servers"
check_output q4  "$(ip link show eth0 | awk '/link\/ether/ {print $2}')"         "4 MAC address of eth0"
check_output q5  "$(cat /sys/class/net/eth0/mtu)"                                "5 MTU of eth0"
check_output q6  $'8088\n9099'                                                   "6 ports of kata-web"
check_output q7  the-password-is-swordfish                                       "7 body of /secret.txt"
check_output q8  404                                                             "8 status of /missing"
check_output q9  tok-7f3a91                                                      "9 X-Kata-Token header"
check_output q10 "hello student, your request was received"                      "10 POST response"
check_output q11 "KATA-BANNER v1.4 ready"                                        "11 banner"
check_output q12 "data.tar.gz: OK"                                               "12 checksum verified"
check_output q13 10.99.0.5                                                       "13 db.kata.internal"
check_cmd    q14 '3 packets transmitted, 3 received'                             "14 ping with 3 packets"
check_output q15 "docs: you followed the redirect"                                "15 body after the redirect"
check_output q16 9099                                                            "16 open port in 9090-9100"

finish
