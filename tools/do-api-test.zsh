#!/bin/zsh

tools=./tools

date=$(date "+%Y%m%d-%H%M")
test_log_file=./log/perf-$date.log

function do-test() {
    # do-test api-name model
    uv run ./test-performance.py -a $1 -m $2 | tee -a $test_log_file
}

do-test deepseek deepseek-chat

do-test aliyun qwen3.6-flash
do-test aliyun qwen3.6-35b-a3b
do-test aliyun qwen3.6-27b
do-test aliyun qwen3.6-plus

do-test siliconflow Qwen/Qwen3.6-35B-A3B
do-test siliconflow Qwen/Qwen3.6-27B

echo "" >> $test_log_file

yaml_file=./log/result-$date.yaml
$tools/conv-log-to-yaml.rb $test_log_file > $yaml_file
$tools/print-table.rb $yaml_file
