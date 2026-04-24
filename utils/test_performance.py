
import os
import time
from datetime import datetime
from types import SimpleNamespace as OpenStruct
from openai import OpenAI
from utils.api_info import supplement_args

def test_tps(opts, message):
    client = OpenAI(api_key=opts.key, base_url=opts.url)

    start_time = time.time()
    response = client.chat.completions.create(
        model=opts.model,
        messages=[
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": message},
        ],
        stream=False
    )
    end_time = time.time()

    interval = end_time - start_time
    num_tokens = response.usage.total_tokens
    tps = num_tokens / interval
    #print(response.choices[0].message.content)
    print(f"Total Time: {interval:.2f}")
    print(f"Total Tokens: {num_tokens}")
    print(f"Tokens per second: {tps:.3f}")
    pass

def test_tps_all(opts):
    test_tps(opts, "简单介绍一下你自己。")
    test_tps(opts, "阐述一下“道可道，非常道”的含义。")
    test_tps(opts, "介绍一下老子和道家思想，并阐述一下“道可道，非常道”的含义，以及此话在《道德经》中的作用、价值、定位。")
    pass


def test_stream(opts):
    client = OpenAI(api_key=opts.key, base_url=opts.url)

    start_time = time.time()
    stream = client.chat.completions.create(
        model=opts.model,
        messages=[
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": "简述道家思想和儒家思想的不同。"},
        ],
        stream=True,
        stream_options={"include_usage": True},
        max_tokens=1000
    )

    first_chunk_time = None
    num_tokens = None
    content = ""
    for chunk in stream:
        if len(chunk.choices) > 0 and chunk.choices[0].delta.content is not None:
            content += chunk.choices[0].delta.content
            if first_chunk_time is None:
                first_chunk_time = time.time()
        if chunk.usage:
            num_tokens = chunk.usage.completion_tokens

    if not num_tokens:
        print("Note: token number not found.")
        num_tokens = len(content) * 3 / 4

    end_time = time.time()

    latency  = first_chunk_time - start_time
    interval = end_time - first_chunk_time
    tps = num_tokens / interval

    print(f"First chunk latency: {latency:.2f}")
    print(f"Stream Time: {interval:.2f}")
    print(f"Stream Tokens: {num_tokens}")
    print(f"Tokens per second: {tps:.3f}")
    pass


def main():
    import argparse
    parser = argparse.ArgumentParser(description="test performance through OpenAI API")
    parser.add_argument("-a", "--api-name", help="name of API in LLM info file")
    parser.add_argument("--url", help="base_url for API")
    parser.add_argument("--key", help="api_key for API")
    parser.add_argument("-m","--model", default="deepseek-chat", help="set model id")
    opts = parser.parse_args()

    def error(msg):
        raise ValueError(msg)

    supplement_args(opts)

    opts.key = opts.key or os.getenv('OPENAI_API_KEY') or error("need key")
    opts.url = opts.url or os.getenv('OPENAI_API_URL') or error("need url")

    now = datetime.now()
    local_now = datetime.now().astimezone()
    date_str  = local_now.strftime("%Y-%m-%dT%H:%M:%S%z")

    print(f"Test Date: {date_str}")
    print( "Run Performance Test:")
    print(f"  API URL: {opts.url}")
    print(f"  API KEY: {opts.key}")
    print(f"  Use Model: {opts.model}")

    test_stream(opts)
