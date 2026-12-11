#!/usr/bin/env ruby

require 'optparse'

@options = {
  prefix: "volume",
  regex: /^volume (\w+)$/i,
  ignore_regex: nil,
}
oparser = OptionParser.new do |opts|
  warn("Usage: #$0 [pdf-file]")

  opts.on("-c", "--chapter", "Split by chapters") do
    # This algorithm fails if a case name starts with a number. I've fixed the
    # one problematic case name for future years.
    @options[:prefix] = "chapter"
    @options[:regex] = /^(\d+) /
    @options[:ignore_regex] = /^volume (\w+)$/i
  end
end

oparser.parse!

file = ARGV[0]
unless file && File.exist?(file)
  puts oparser
  exit 1
end

start_page = 1
last_vol = '0'

def make_pdf(infile, vol, start, stop)
  return if vol.nil?
  return unless stop == 'end' || stop > start

  pages = "#{start}-#{stop}"
  filename = "#{@options[:prefix]}-#{vol}.pdf"
  puts "Placing pages #{pages} into #{filename}"

  system("cpdf", "-merge", infile, pages, "-o", filename)
end

IO.popen([ "cpdf", "-list-bookmarks", file ], 'r') do |io|
  io.each do |line|
    unless (m = line.match(/^(\d+) \"(.*?)\" (\d+) /))
      warn "Unexpected line #{line}"
    end
    level, text, page = m[1].to_i, m[2], m[3].to_i

    if @options[:ignore_regex]&.match(text)
      make_pdf(file, last_vol, start_page, page)
      last_vol = nil
      start_page = page
    end

    next unless (m = text.match(@options[:regex]))
    vol = m[1].downcase

    make_pdf(file, last_vol, start_page, page)

    last_vol = vol
    start_page = page
  end
end

make_pdf(file, last_vol, start_page, 'end')

