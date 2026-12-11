#!/usr/bin/env ruby

#	Organize Imports
#	Copyright Gamua GmbH. All Rights Reserved.
#
#	This program is free software. You can redistribute and/or modify it
#	in accordance with the terms of the accompanying license agreement.

require 'optparse'

ROOT = File.expand_path('../..', __dir__)
DEFAULT_PATHS = %w[starling/src tests/src samples].map { |path| File.join(ROOT, path) }

# Consecutive import lines, possibly separated by blank lines.
IMPORT_REGION = /^[ \t]*import [^\n]+;[ \t]*\r?\n(?:(?:[ \t]*\r?\n)*[ \t]*import [^\n]+;[ \t]*\r?\n)*/

# The blank lines that follow a region go away with it, if all its imports are removed.
IMPORT_REGION_WITH_TRAILING_BLANKS = /(#{IMPORT_REGION})((?:[ \t]*\r?\n)*)/

# Compares package segments, so that 'Matrix' comes before 'Matrix3D'.
def segments(import)
  import.delete_prefix('import ').delete_suffix(';').split('.')
end

def imports_in(region)
  region.lines.map(&:strip).reject(&:empty?).uniq
end

# Any used class or function appears by name in the code. A name that's only mentioned in a
# comment counts as used, too: that misses a few unused imports, but never removes a used one.
def unused_imports(source)
  code = source.gsub(IMPORT_REGION, '')
  imports_in(source.scan(IMPORT_REGION).join).reject do |import|
    name = segments(import).last
    name == '*' || code.match?(/(?<![\w$])#{Regexp.escape(name)}(?![\w$])/)
  end
end

# Sorts the imports and puts each top-level package (flash, starling, ...) into its own block.
def sort_region(region, removed_imports)
  indent = region[/\A[ \t]*/]
  newline = region.include?("\r\n") ? "\r\n" : "\n"
  imports = (imports_in(region) - removed_imports).sort_by { |import| segments(import) }
  blocks = imports.chunk { |import| segments(import).first }.map do |_, block|
    block.map { |import| indent + import + newline }.join
  end
  blocks.join(newline)
end

def organize(source, removed_imports)
  source.gsub(IMPORT_REGION_WITH_TRAILING_BLANKS) do
    region, trailing_blanks = $1, $2
    sorted = sort_region(region, removed_imports)
    sorted.empty? ? '' : sorted + trailing_blanks
  end
end

fix = false
OptionParser.new do |opts|
  opts.banner = "Usage: organize_imports.rb [--fix] [file or folder ...]\n" \
                "Checks that the imports in ActionScript files are sorted alphabetically\n" \
                "and that all of them are used.\n" \
                "Without arguments, it checks the library, the tests and the samples."
  opts.on('--fix', 'Sort the imports and remove unused ones instead of only reporting them') do
    fix = true
  end
end.parse!

paths = ARGV.empty? ? DEFAULT_PATHS : ARGV
files = paths.flat_map { |path| File.directory?(path) ? Dir["#{path}/**/*.as"] : [path] }.sort

messages = files.flat_map do |file|
  source = File.read(file)
  unused = unused_imports(source)
  result = organize(source, unused)
  next [] if result == source

  File.write(file, result) if fix

  messages = unused.map do |import|
    "#{fix ? 'Removed unused' : 'Unused'} import '#{segments(import).join('.')}': #{file}"
  end
  messages << "#{fix ? 'Sorted' : 'Unsorted'} imports: #{file}" if organize(source, []) != source
  messages
end

puts messages

if !fix && !messages.empty?
  puts "Run 'util/organize_imports/organize_imports.rb --fix' to fix them."
  exit 1
end
