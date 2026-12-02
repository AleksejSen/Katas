#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"

cat > employees.csv <<'EOF'
name,dept,city,salary,start
Anna,Engineering,Stockholm,62000,2019-03-01
Bjorn,Sales,Gothenburg,48000,2020-07-15
Cecilia,Engineering,Malmo,71000,2017-01-09
David,Support,Stockholm,39000,2021-11-01
Elin,Marketing,Uppsala,45500,2022-02-14
Fredrik,Engineering,Stockholm,58000,2023-05-02
Greta,Sales,Malmo,51000,2018-09-30
Hugo,HR,Gothenburg,47000,2016-04-11
Ida,Engineering,Gothenburg,66500,2020-01-20
Johan,Support,Uppsala,40500,2022-08-08
Karin,Sales,Stockholm,53500,2019-12-01
Lars,Engineering,Uppsala,74500,2015-06-15
Maja,Marketing,Stockholm,49500,2021-03-03
Nils,Support,Malmo,41500,2023-01-16
Olivia,Engineering,Malmo,60500,2022-10-10
Per,Sales,Uppsala,46000,2024-02-01
Rut,Support,Gothenburg,42500,2020-05-25
Sven,Marketing,Gothenburg,44000,2018-07-07
Tove,Engineering,Stockholm,69000,2016-11-11
Ulf,Sales,Stockholm,50500,2017-08-21
EOF

printf '%s\n' '12K  access.log' '3.5M  backup.tar' '512  motd' '1G  db.dump' \
    '700K  app.log' '24M  core.1234' '2.1G  video.mp4' '96K  syslog' > sizes.txt
printf '%s\n' 1.10.0 1.2.0 1.9.3 2.0.0 1.10.12 1.2.10 0.9.9 10.0.1 1.10.2 > versions.txt
for w in Error error ERROR timeout Timeout disk error Disk ok OK ok Error timeout error Warn warn error ok; do
    echo "$w"; done > words.txt
printf '%s\n' alpha beta gamma beta delta alpha epsilon zeta beta eta gamma theta > dupes.txt
printf '%s\n' SE-2024-00017-X NO-2023-00102-B SE-2021-00003-A DK-2024-00400-C \
    FI-2023-00011-X SE-2022-00999-Z NO-2021-00042-K > ids.txt
printf '%s\n' Ada Linus Grace Ken Margaret > first.txt
printf '%s\n' Lovelace Torvalds Hopper Thompson Hamilton > last.txt

# Wide inventory: too wide for one terminal line, made for column + less -S
owners=(anna bjorn cecilia david elin fredrik greta hugo ida johan)
oses=(debian-12 debian-13 ubuntu-22.04 ubuntu-24.04 rocky-9)
sites=(sto-dc1 sto-dc2 got-dc1 mmx-edge)
roles=(web db cache queue batch)
{
    echo 'host,ip,os,cpus,ram_gb,site,rack,role,notes,owner'
    for i in $(seq 1 250); do
        printf 'srv-%03d,10.%d.%d.%d,%s,%d,%d,%s,R%02d,%s,%s,%s\n' "$i" \
            $(( i % 4 + 1 )) $(( i / 50 )) $(( i * 7 % 250 + 1 )) \
            "${oses[i % 5]}" $(( (i % 4 + 1) * 4 )) $(( (i % 3 + 1) * 16 )) \
            "${sites[i % 4]}" $(( i % 20 + 1 )) "${roles[i * 3 % 5]}" \
            "patched $(( i % 28 + 1 )) days ago; backup policy B$(( i % 3 + 1 )); monitored by zabbix" \
            "${owners[i * 7 % 10]}"
    done
} > servers.csv
printf '%s\n' 'Mar backup-03' 'Jan backup-01' 'Dec backup-12' 'Feb backup-02' \
    'Oct backup-10' 'Jul backup-07' > months.txt

give_to_student
