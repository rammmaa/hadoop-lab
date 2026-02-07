#!/usr/bin/env bash
set -euo pipefail

/scripts/00_wait.sh

hdfs dfs -mkdir -p /lab/input /lab/output || true

printf "%s\n" \
"hello hadoop hdfs yarn mapreduce" \
"hello hadoop" \
"yarn schedules containers" \
"hdfs stores blocks blocks blocks" \
> /tmp/sample.txt

hdfs dfs -rm -f /lab/input/sample.txt >/dev/null 2>&1 || true
hdfs dfs -put /tmp/sample.txt /lab/input/

echo "=== hdfs ls ==="
hdfs dfs -ls /lab/input

echo "=== hdfs cat ==="
hdfs dfs -cat /lab/input/sample.txt

echo "=== fsck (blocks/locations) ==="
hdfs fsck /lab/input/sample.txt -files -blocks -locations
