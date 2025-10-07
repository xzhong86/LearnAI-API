#!/bin/bash

. api-env.sh

set-api-sf  # silicon flow
show-api-env
has_qwen3=$(python ./list-models.py | grep Qwen3-30B-A3B-Instruct-2507)
[ -n "$has_qwen3" ] || exit 1

test_log_file=./test-perf.log

touch $test_log_file
date +"Test Date: %Y-%m-%dT%H:%M:%S%z" >> $test_log_file
python ./test-performance.py -m Qwen/Qwen3-30B-A3B-Instruct-2507 >> $test_log_file

python ./test-performance.py -m deepseek-ai/DeepSeek-V3.1 >> $test_log_file

set-api-ds
python ./test-performance.py -m deepseek-chat >> $test_log_file

set-api-ali
python ./test-performance.py -m qwen3-235b-a22b >> $test_log_file
python ./test-performance.py -m qwen3-30b-a3b >> $test_log_file

echo "" >> $test_log_file
