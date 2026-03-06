require 'tty-live'
require 'glamour'

module Streamd
  VERSION = "0.1.1"

  def self.print(stream)
    whole = ""
    live = TTY::Live.new

    enum = Enumerator.new do |e|
      in_code_block = false
      stream.each do |chunk|
        curr = ""
        chunk.each_char do |char|
          whole << char
          if whole =~ /\n`{3}[^`]\z/
            in_code_block = !in_code_block
          end
          if whole =~ /\n[\n\s\t]*\n[^\n]\z/ && !in_code_block
            e << [curr, true]
            curr = char
            next
          end
          curr << char
        end
        e << [curr, false]
      end
    end

    current = ""
    enum.each do |chunk, neo|
      current << chunk
      styled = Glamour.render(current, style: 'dracula', width: 180, preserve_newlines: true)
      live.update(styled)
      if neo
        Kernel.print live.clear_lines(2)
        live = TTY::Live.new 
        current.clear
      end
    end

    whole
  end
end
