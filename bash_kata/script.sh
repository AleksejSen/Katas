#!/bin/bash

FILE="11_find.md"

while IFS= read -r line; do
  echo "Line: ${line}"
done <${FILE}
