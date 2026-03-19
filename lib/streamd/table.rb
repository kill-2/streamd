require 'terminal-table'
require 'redcarpet'
require 'delegate'

module Streamd
  class Table < Redcarpet::Render::Base
    class FixedStyle < SimpleDelegator
      VERTICALS = [' '] * 3
      HORIZONTALS = ['─'] * 6
      def vertical; VERTICALS; end
      def horizontal(_); HORIZONTALS; end
    end

    # ANSI color codes
    BOLD = "\033[1m"
    DIM = "\033[2m"
    ITALIC = "\033[3m"
    UNDERLINE = "\033[4m"
    STRIKETHROUGH = "\033[9m"

    # Colors
    GRAY = "\033[90m"

    # Reset
    RESET = "\033[0m"

    class << self
      def create
        Redcarpet::Markdown.new(self,
          tables: true, fenced_code_blocks: true,
          space_after_headers: true, no_intra_emphasis: true
        )
      end
    end

    def table(header, body)
      Terminal::Table.new do |t|
        t.headings = header[1..-1].split('|')
        t.rows = body.split("\n").map{|row| row[1..-1].split('|')}
        t.style = { :border_top => false, :border_bottom => false }
        t.instance_variable_set(:@style, FixedStyle.new(t.style))
      end.to_s
    end

    def table_row(content)
      "#{content}\n"
    end

    def table_cell(content, alignment, header = false)
      "|#{content.strip}"
    end

    def codespan(code)
      "\e[38;2;80;250;123m#{code}#{RESET}"
    end

    def double_emphasis(text)
      "\e[38;2;255;184;108;1m#{text}#{RESET}"
    end

    def emphasis(text)
      "\e[38;2;255;184;108;1m#{text}#{RESET}"
    end

    def image(link, title, alt_text)
      alt_text ||= ""
      "#{GRAY}[image: #{alt_text}]#{RESET}"
    end

    def linebreak
      "\n"
    end

    def link(link, title, content)
      "\e[38;2;255;121;198m#{content}#{RESET}\e[38;2;139;233;253;4m#{UNDERLINE}#{link}#{RESET}"
    end

    def raw_html(raw_html)
      raw_html
    end

    def triple_emphasis(text)
      "#{BOLD}#{ITALIC}#{UNDERLINE}#{text}#{RESET}"
    end

    def strikethrough(text)
      "#{STRIKETHROUGH}#{text}#{RESET}"
    end

    def superscript(text)
      # Superscript approximation using superscript Unicode characters
      mapping = {
        '0' => '⁰', '1' => '¹', '2' => '²', '3' => '³', '4' => '⁴',
        '5' => '⁵', '6' => '⁶', '7' => '⁷', '8' => '⁸', '9' => '⁹',
        '+' => '⁺', '-' => '⁻', '=' => '⁼', '(' => '⁽', ')' => '⁾'
      }
      text.each_char.map { |c| mapping[c] || c }.join
    end

    def underline(text)
      "#{UNDERLINE}#{text}#{RESET}"
    end

    def highlight(text)
      "#{BOLD}#{text}#{RESET}"
    end

    def quote(text)
      "#{ITALIC}#{text}#{RESET}"
    end

    def footnote_ref(number)
      "#{DIM}[#{number}]#{RESET}"
    end

    # Low level rendering
    def entity(text)
      text
    end

    def normal_text(text)
      text
    end
  end
end
