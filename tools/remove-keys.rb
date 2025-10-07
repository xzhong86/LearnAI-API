#!/usr/bin/env ruby

ARGF.each do |line|
  if line =~ /KEY=['"](sk-)(\w+)['""]/
    #puts "match key: #{$1}#{$2}"
    puts line.sub($2, "")
  else
    puts line
  end
end
