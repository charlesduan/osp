#!/usr/bin/env ruby

file = ARGV[0]

unless file && File.exist?(file)
  warn("Usage: #$0 [pdf-file]")
  exit 1
end

start_page = 1
last_vol = '0'

def make_pdf(infile, vol, start, stop)
  if stop == 'end' || stop > start
    p [
      "cpdf",
      "-merge", infile, "#{start}-#{stop}",
      "-o", "volume-#{vol}.pdf"
    ]
    system(
      "cpdf",
      "-merge", infile, "#{start}-#{stop}",
      "-o", "volume-#{vol}.pdf"
    )
  end
end

IO.popen([ "cpdf", "-list-bookmarks", file ], 'r') do |io|
  io.each do |line|
    unless (m = line.match(/^(\d+) \"(.*?)\" (\d+) /))
      warn "Unexpected line #{line}"
    end
    level, text, page = m[1].to_i, m[2], m[3].to_i

    next unless (m = text.match(/^volume (\w+)$/i))
    vol = m[1].downcase

    make_pdf(file, last_vol, start_page, page)

    last_vol = vol
    start_page = page
  end
end

make_pdf(file, last_vol, start_page, 'end')

