#!/usr/bin/env bash
set -euo pipefail

/scripts/00_wait.sh

hdfs dfs -mkdir -p /lab/input /lab/output || true

if ! hdfs dfs -test -e /lab/input/sample.txt; then
  /scripts/10_hdfs_demo.sh >/dev/null
fi

hdfs dfs -rm -r -f /lab/output/wc >/dev/null 2>&1 || true

JAR="$(ls -1 /opt/hadoop-*/share/hadoop/mapreduce/hadoop-mapreduce-examples-*.jar | head -n 1)"
echo "JAR=$JAR"

hadoop jar "$JAR" wordcount /lab/input /lab/output/wc

echo "=== output files ==="
hdfs dfs -ls /lab/output/wc

echo "=== top 20 ==="
hdfs dfs -cat /lab/output/wc/part-r-00000 | head -n 20
