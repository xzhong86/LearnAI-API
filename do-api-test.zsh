#!/bin/zsh

test_log_file=./perf-report.log

function do-test() {
    model=$1
    python ./test-performance.py -m $model | tee -a $test_log_file
}

source api-env.zsh

set-api-sf  # silicon flow
show-api-env
has_qwen3=$(python ./list-models.py | grep Qwen3-30B-A3B-Instruct-2507)
[ -n "$has_qwen3" ] || exit 1

touch $test_log_file
date +"Test Date: %Y-%m-%dT%H:%M:%S%z" | tee -a $test_log_file

do-test Qwen/Qwen3-30B-A3B-Instruct-2507
do-test deepseek-ai/DeepSeek-V3.1

set-api-ds
do-test deepseek-chat

set-api-ali
do-test qwen3-235b-a22b
do-test qwen3-30b-a3b

echo "" >> $test_log_file
