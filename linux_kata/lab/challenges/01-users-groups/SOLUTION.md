# Solution: users and groups

```bash
# 1. groups
sudo groupadd developers
sudo groupadd ops

# 2. alice
sudo useradd -m -s /bin/bash -c "Alice Andersson" -G developers alice

# 3. bob
sudo useradd -m -s /bin/bash -G developers,ops,sudo bob

# 4. carol: -a (append) is essential, without it she loses "support"
sudo usermod -aG ops carol
id carol

# 5. olduser + home directory
sudo userdel -r olduser

# 6. lock contractor (either command works)
sudo usermod -L contractor        # or: sudo passwd -l contractor
sudo passwd -S contractor         # second field "L" = locked
# Stricter: also stop key-based logins and expire the account
#   sudo usermod -s /usr/sbin/nologin contractor
#   sudo usermod -e 1 contractor

# 7. delete group
sudo groupdel legacy

# 8. password + force change at first login
echo 'alice:Welcome2024!' | sudo chpasswd
sudo passwd -e alice              # or: sudo chage -d 0 alice
sudo chage -l alice
```

Note: in an interactive session you would usually type `sudo passwd alice`
and enter the password at the prompt. `chpasswd` is the scriptable version.
