
function set-api-ds() {
    export OPENAI_API_KEY="sk-"
    export OPENAI_API_URL="https://api.deepseek.com"
}

function set-api-sf() {
    export OPENAI_API_KEY="sk-"
    export OPENAI_API_URL="https://api.siliconflow.cn/v1"
}

# https://bailian.console.aliyun.com/?tab=api#/api/?type=model&url=2712576
function set-api-ali() {
    export OPENAI_API_KEY="sk-"
    export OPENAI_API_URL="https://dashscope.aliyuncs.com/compatible-mode/v1"
}

function show-api-env() {
    echo "OPENAI_API_KEY=$OPENAI_API_KEY"
    echo "OPENAI_API_URL=$OPENAI_API_URL"
}

function unset-api-env() {
    unset OPENAI_API_KEY
    unset OPENAI_API_URL
}
