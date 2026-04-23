
import os
from openai import OpenAI
from utils.api_info import supplement_args

def list_models(opts):
    client = OpenAI(api_key=opts.key, base_url=opts.url)
    models = client.models.list().data
    models.sort(key=lambda m: m.id)
    for mod in models:
        #print(f"- {mod.owned_by} : {mod.id}")
        print(f"- {mod.id}")


def main():
    import argparse
    parser = argparse.ArgumentParser(description="list models through OpenAI API")
    parser.add_argument("-a", "--api-name", help="name of API in LLM info file")
    parser.add_argument("--url", help="base_url for API")
    parser.add_argument("--key", help="api_key for API")

    args = parser.parse_args()
    args.key = args.key or os.getenv('OPENAI_API_KEY')
    args.url = args.url or os.getenv('OPENAI_API_URL')

    supplement_args(args)

    assert args.key, "Need key"
    assert args.url, "Need url"

    print(f"List Models in:")
    print(f"  Url: {args.url}")
    print(f"  Key: {args.key}")
    list_models(args)
