
def read_keys(file_path):
    keys = {}
    with open(file_path, 'r', encoding='utf-8') as f:
        for lineno, line in enumerate(f, 1):
            line = line.strip()
            if not line or line.startswith('#'):
                continue

            if '=' not in line:
                raise ValueError(
                    f"Format error in file {file_path}:{lineno}"
                )

            key, value = line.split('=', 1)

            key = key.strip()
            value = value.strip()
            if not key or not value:
                raise ValueError(
                    f"Empty key or value in file {file_path}:{lineno}"
                )

            keys[key] = value

    return keys

def get_api_info(name, info_file, keys_file):
    import yaml
    with open(info_file, 'r', encoding='utf-8') as f:
        data = yaml.safe_load(f)
        keys = read_keys(keys_file)
        for info in data:
            if info['name'] == name:
                key_name = info['key']
                key = keys.get(key_name, None)
                if not key:
                    raise ValueError(f"Bad key name {key_name}")
                info['key'] = key
                return info
    return None

def supplement_args(args):
    if args.api_name:
        info_file = './resources/llm-api-info.yaml'
        keys_file = './resources/keys-raw.txt'
        info = get_api_info(args.api_name, info_file, keys_file)
        args.key = args.key or info['key']
        args.url = args.url or info['url']
        if hasattr(args, 'model'):
            args.model = args.model or info['model']

