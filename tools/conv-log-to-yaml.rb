#!/usr/bin/env ruby

require 'yaml'

matrics = {
  url:   /API URL: (\S+)/,
  model: /Use Model: (\S+)/,
  first_chunk_latency: /First chunk latency: (\S+)/,
  stream_time: /(Total|Stream) Time: (\S+)/,
  num_tokens:  /(Total|Stream) Tokens: (\S+)/,
  tokens_ps:   /Tokens per second: (\S+)/,
}

res = nil
date = nil
results = []
ARGF.each do |line|
  if line =~ /^Test Date: (.*)/
    date = $1
  elsif line =~ /^Run Performance Test:/
    results << res if res
    res = Hash.new
    res["date"] = date
  else
    matrics.each do |key, regex|
      if m = regex.match(line)
        res[key.to_s] = m[-1]
      end
    end
  end
end
results << res if res

print(YAML.dump(results))
