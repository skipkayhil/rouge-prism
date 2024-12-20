# frozen_string_literal: true

require "rouge"
require_relative "prism/version"

module Rouge
  module Prism
    class Lexer < Rouge::Lexer
      title "Ruby"
      desc "The Ruby programming language (ruby-lang.org)"
      tag 'ruby'
      aliases 'rb'
      filenames '*.rb', '*.ruby', '*.rbw', '*.rake', '*.gemspec', '*.podspec',
                'Rakefile', 'Guardfile', 'Gemfile', 'Capfile', 'Podfile',
                'Vagrantfile', '*.ru', '*.prawn', 'Berksfile', '*.arb',
                'Dangerfile', 'Fastfile', 'Deliverfile', 'Appfile'

      mimetypes 'text/x-ruby', 'application/x-ruby'

      def self.detect?(text)
        return true if text.shebang? 'ruby'
      end

      PRISM_TO_ROUGE = {
        __END__: Comment::Preproc,
        BACKTICK: Literal::String::Backtick,
        BRACE_LEFT: Punctuation,
        BRACE_RIGHT: Punctuation,
        BRACKET_LEFT: Punctuation,
        BRACKET_LEFT_ARRAY: Punctuation,
        BRACKET_RIGHT: Punctuation,
        CHARACTER_LITERAL: Literal::String::Char,
        CLASS_VARIABLE: Name::Variable::Class,
        COLON: Punctuation,
        COLON_COLON: Punctuation,
        COMMA: Punctuation,
        COMMENT: Comment,
        CONSTANT: Name::Constant,
        DOT: Punctuation,
        DOT_DOT: Operator,
        DOT_DOT_DOT: Operator,
        EMBDOC_BEGIN: Comment,
        EMBDOC_END: Comment,
        EMBDOC_LINE: Comment,
        EMBVAR: Literal::String::Interpol,
        EMBEXPR_BEGIN: Literal::String::Interpol,
        EMBEXPR_END: Literal::String::Interpol,
        EOF: Comment::Preproc,
        EQUAL: Operator,
        EQUAL_EQUAL: Operator,
        FLOAT: Literal::Number::Float,
        GLOBAL_VARIABLE: Name::Variable::Global,
        GREATER: Keyword,
        GREATER_EQUAL: Keyword,
        HEREDOC_END: Literal::String::Heredoc,
        HEREDOC_START: Literal::String::Heredoc,
        IDENTIFIER: Name,
        IGNORED_NEWLINE: Text::Whitespace,
        INSTANCE_VARIABLE: Name::Variable::Instance,
        INTEGER: Literal::Number::Integer,
        KEYWORD_ALIAS: Keyword,
        KEYWORD_AND: Keyword,
        KEYWORD_BEGIN: Keyword,
        KEYWORD_BREAK: Keyword,
        KEYWORD_CLASS: Keyword,
        KEYWORD_DEF: Keyword,
        KEYWORD_DEFINED: Keyword,
        KEYWORD_DO: Keyword,
        KEYWORD_END: Keyword,
        KEYWORD_IF: Keyword,
        KEYWORD_IF_MODIFIER: Keyword,
        KEYWORD_MODULE: Keyword,
        KEYWORD_NIL: Keyword,
        KEYWORD_NOT: Keyword,
        KEYWORD_OR: Keyword,
        KEYWORD_RETURN: Keyword,
        KEYWORD_SELF: Keyword,
        KEYWORD_SUPER: Keyword,
        KEYWORD_UNLESS_MODIFIER: Keyword,
        KEYWORD_TRUE: Keyword::Pseudo,
        KEYWORD_WHILE: Keyword,
        LABEL: Literal::String::Symbol,
        LAMBDA_BEGIN: Punctuation,
        LESS: Punctuation,
        LESS_LESS: Punctuation,
        LESS_LESS_EQUAL: Operator,
        METHOD_NAME: Name::Function,
        MINUS: Operator,
        NEWLINE: Text::Whitespace,
        NUMBERED_REFERENCE: Name::Variable::Global,
        PARENTHESIS_LEFT: Punctuation,
        PARENTHESIS_RIGHT: Punctuation,
        PERCENT: Operator,
        PERCENT_EQUAL: Operator,
        PERCENT_LOWER_I: Literal::String::Other,
        PERCENT_LOWER_W: Literal::String::Other,
        PERCENT_LOWER_X: Literal::String::Other,
        PERCENT_UPPER_I: Literal::String::Other,
        PERCENT_UPPER_W: Literal::String::Other,
        PIPE: Operator,
        PIPE_EQUAL: Operator,
        PIPE_PIPE: Operator,
        PLUS: Punctuation,
        PLUS_EQUAL: Operator,
        UMINUS: Text, # TODO
        UPLUS: Text, # TODO
        QUESTION_MARK: Punctuation,
        REGEXP_BEGIN: Literal::String::Regex,
        REGEXP_END: Literal::String::Regex,
        SEMICOLON: Punctuation,
        SLASH: Punctuation,
        SLASH_EQUAL: Operator,
        STAR: Operator,
        STRING_BEGIN: Literal::String::Other,
        STRING_CONTENT: Literal::String,
        STRING_END: Literal::String::Other,
        SYMBOL_BEGIN: Literal::String::Symbol,
        WORDS_SEP: Text::Whitespace,
      }

      def stream_tokens(string)
        require "prism"

        last_byte = 0

        values = Prism.lex(string).value

        values.each_with_index do |(token, _), i|
          if (missing_spaces = token.location.start_offset - last_byte) && missing_spaces > 0
            yield [Text::Whitespace, " " * missing_spaces]
          end

          binding.irb if token.value == "d"
          raise "#{token.type}: #{token.value}" unless PRISM_TO_ROUGE.key? token.type

          yield [PRISM_TO_ROUGE.fetch(token.type), token.value]

          last_byte = token.location.end_offset
        end
      end
    end
  end
end
