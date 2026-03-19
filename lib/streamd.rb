require 'tty-live'
require 'streamd/code'
require 'streamd/table'

module Streamd
  def self.print(stream)
    whole = ""
    live = TTY::Live.new
    in_table_block = false

    enum = Enumerator.new do |e|
      stream.each do |chunk|
        curr = ""
        chunk.each_char do |char|
          whole << char
          last_line = whole.each_line.reduce{|_, line| line}
          # code
          code_delimiters = whole.scan(/\n[ \t]*`{3}\w*\n/).size
          if code_delimiters.odd?
            curr << char
            next
          end
          if code_delimiters > 0 && code_delimiters.even? && last_line =~ /\n[ \t]*`{3}\w*\n\Z/
            e << [curr, true]
            curr = char
            next
          end
          # table
          if in_table_block && last_line !~ /\A[ \t]*\|/
            in_table_block = false
            e << [curr, true]
            curr = last_line
            next
          end
          if last_line =~ /\A[ \t]*\|/
            in_table_block = true
            curr << char
            next
          end
          if char == "\n"
            e << [curr, true]
            curr = ""
            next
          end
          curr << char
        end
        e << [curr, false]
      end
    end

    # name = 0
    table = Table.create
    code = Code.new
    current = ""
    enum.each do |chunk, neo|
      current << chunk

      styled =
        case current
        when /^\|/
          table.render(current).lines.map{|l| "  #{l}"}.join
        when /\A[ \t]*```(\w+)?\s*\n?(.*?)(?:^[ \t]*```$|\z)/m
          code.render($1, $2).lines.map{|l| "  #{l}"}.join
        else
          current
        end

      # File.open("/tmp/streamd.current.#{name}.txt", 'w'){|f| f.puts current}
      live.update(styled)
      if neo
        # name += 1
        puts "\n"
        live = TTY::Live.new
        current.clear
      end
    end

    puts "\n"

    whole
  end
end
