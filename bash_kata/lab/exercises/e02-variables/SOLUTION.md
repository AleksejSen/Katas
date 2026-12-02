# Solution: variables

```bash
# q1.sh
name=Ada
age=36
echo "My name is $name and I am $age years old"

# q2.sh
echo "home=$HOME"
export MY_VAR=custom_value
bash -c 'echo "child sees $MY_VAR"'

# q3.sh
s=$1
echo "${#s}"
echo "${s/Bash/Shell}"
echo "${s^^}"
echo "${s:6:5}"

# q4.sh
p=$1
file=${p##*/}
echo "$file"
echo "${p%/*}"
echo "${file%.*}"
echo "${file##*.}"

# q5.sh
n=$(ls etc/*.conf | wc -l)
echo "found $n config files"

# q6.sh
a=$1 b=$2
echo $(( a + b ))
echo $(( a - b ))
echo $(( a * b ))
echo $(( a / b ))
echo $(( a % b ))

# q7.sh
echo "Hello, ${1:-Guest}!"

# q8.sh
echo "${GREETING:=Hello}"
echo "$GREETING"

# q9.sh
name=${1:?usage: q9.sh NAME}
echo ok

# q10.sh
file="my report.txt"
mkdir -p /tmp/kata-e02
touch "/tmp/kata-e02/$file"
ls /tmp/kata-e02
```

## Why

- `name = Ada` (with spaces) runs a **command** called `name` with the
  arguments `=` and `Ada`. Assignments have no spaces.
- A plain variable lives in this shell only. `export` puts it in the
  **environment**, which every child process gets a copy of.
- In q2, `bash -c "echo $MY_VAR"` (double quotes) would also print the
  right thing, but only because the parent expanded it first. Single quotes
  prove the child sees it.
- Without quotes, `touch /tmp/kata-e02/$file` splits the value at the space
  and makes `my` and `report.txt`. Quote every expansion unless you
  **want** splitting.
- `${1:?msg}` prints `msg` to stderr and exits a script with status 1.
