#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_answer 04-top-ips.txt    "$(cat "$STATE/top5")"   "top 5 IPs"
check_answer 04-unique-ips.txt "$(cat "$STATE/unique")" "number of unique IPs"
check_answer 04-404-ip.txt     "$(cat "$STATE/404ip")"  "IP with the most 404s"
check_answer 04-top-url.txt    "$(cat "$STATE/topurl")" "most requested URL path"
check_answer 04-hour10.txt     "$(cat "$STATE/hour10")" "requests between 10:00 and 10:59"
check_answer 04-5xx.txt        "$(cat "$STATE/5xx")"    "number of 5xx responses"
check_answer 04-bruteforce.txt "$(cat "$STATE/brute")"  "SSH brute-force IPs"

finish
