#!/usr/bin/env ruby

require 'yaml'
require 'terminal-table'
require 'public_suffix'

def read_log(logfile)

end

def get_name_from_url(url)
  clean_url = url.sub(/^https?:\/\//, '').split('/').first
  domain = PublicSuffix.parse(clean_url)
  domain.sld
end

def get_table_from_data(data)
  tab = { head: %w[name model latency TPS tokens], rows: [] }
  data.each do |ele|
    name = get_name_from_url(ele['url'])
    latency = ele['first_chunk_latency']
    tab[:rows] << [ name, ele['model'], latency, ele['tokens_ps'], ele['num_tokens'] ]
  end
  tab
end

def print_table(tab)
  table = Terminal::Table.new(
    title: "LLM API Performance Report",
    headings: tab[:head],
    rows: tab[:rows]
  )
  puts table
end

# main
require 'optparse'
OptionParser.new do |op|
  op.banner = "print-table.rb [options] file(.yaml|.csv|.log)"
end.parse!

file = ARGV[0] or fail "missing input file!"

if file =~ /\.yaml$/
  data = YAML.load_file(file)
else
  fail "file format not supported yet!"
end
tab = get_table_from_data(data)
print_table(tab)
