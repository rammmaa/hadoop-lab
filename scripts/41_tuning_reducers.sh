#!/usr/bin/env bash
set -euo pipefail

/scripts/00_wait.sh

hdfs dfs -mkdir -p /lab/input /lab/output || true

if ! hdfs dfs -test -e /lab/input/sample.txt; then
  /scripts/10_hdfs_demo.sh >/dev/null
fi

JAR="$(ls -1 /opt/hadoop-*/share/hadoop/mapreduce/hadoop-mapreduce-examples-*.jar | head -n 1)"

hdfs dfs -rm -r -f /lab/output/wc_r1 >/dev/null 2>&1 || true
hdfs dfs -rm -r -f /lab/output/wc_r4 >/dev/null 2>&1 || true

echo "=== reducers=1 ==="
time hadoop jar "$JAR" wordcount -D mapreduce.job.reduces=1 /lab/input /lab/output/wc_r1
hdfs dfs -ls /lab/output/wc_r1

echo "=== reducers=4 ==="
time hadoop jar "$JAR" wordcount -D mapreduce.job.reduces=4 /lab/input /lab/output/wc_r4
hdfs dfs -ls /lab/output/wc_r4
