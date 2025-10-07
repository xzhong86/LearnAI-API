
from openai import OpenAI
import os

def create_client():
    key = os.getenv('OPENAI_API_KEY')
    url = os.getenv('OPENAI_API_URL')
    client = OpenAI(api_key=key, base_url=url)
    return client

def get_response(client, model=None, message=None, stream=False):
    model    = model or "deepseek-chat"
    message  = message or "介绍一下你自己"
    response = client.chat.completions.create(
        model=model,
        messages=[
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": message },
        ],
        stream=stream
    )
    return response

def get_last_chunk(stream):
    last_chunk = None
    for chunk in stream:
        last_chunk = chunk
    return last_chunk

