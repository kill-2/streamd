require 'rouge'

module Streamd
  class Code
    def initialize
      @formater = Rouge::Formatters::TerminalTruecolor.new
    end

    def render(lang, code)
      fancy = Rouge::Lexer.find_fancy(lang, code) || Rouge::Lexers::PlainText
      @formater.format fancy.lex(code)
    end
  end
end
