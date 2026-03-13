require 'tty-live'
require 'glamour'
require 'streamd/renderer'

module Streamd
  def self.print(stream)
    whole = ""
    live = TTY::Live.new
    renderer = Renderer.create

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

    # name = 0
    current = ""
    enum.each do |chunk, neo|
      current << chunk
      styled =
        if current =~ /^\|/
          renderer.render(current)
        else
          Glamour.render(current, style: 'dracula', width: 180, preserve_newlines: true)
        end

      styled =
        case
        when current =~ /\A```/
          "    " + styled.gsub(/\A[\s\n]*(\e\[[0-9;]*m[\s\n]*\e\[0m[\s\n]*)+/m, '').gsub(/(\e\[[0-9;]*m[\s\n]*\e\[0m[\s\n]*)+[\s\n]*\Z/m, '').strip
        when current =~ /\A\*\*\*/ || current =~ /\A---/ || current =~ /\A___/
          styled.gsub(/\e\[[0-9;]*m[\s\n]*\e\[0m/m, '').strip
        when current =~ /^\|/
          styled.each_line.map{|l| "  #{l}"}.join
        else
          "  " + styled.gsub(/\e\[[0-9;]*m[\s\n]*\e\[0m/m, '').strip
        end


      # File.open("/tmp/streamd.#{name}.txt", 'w'){|f| f.puts styled}
      live.update(styled)
      if neo
        # name += 1
        puts "\n\n"
        live = TTY::Live.new 
        current.clear
      end
    end

    puts "\n\n"

    whole
  end
end
