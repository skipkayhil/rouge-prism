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
        BACKTICK: Str::Backtick,
        BRACE_LEFT: Punctuation,
        BRACE_LEFT_HASH: Punctuation,
        BRACE_RIGHT: Punctuation,
        BRACKET_LEFT: Punctuation,
        BRACKET_LEFT_ARRAY: Punctuation,
        BRACKET_RIGHT: Punctuation,
        CHARACTER_LITERAL: Str::Char,
        CLASS_VARIABLE: Name::Variable::Class,
        COLON: Punctuation,
        COLON_COLON: Operator,
        COMMA: Punctuation,
        COMMENT: Comment::Single,
        # CONSTANT: Name::Constant,
        DOT: Punctuation,
        DOT_DOT: Operator,
        DOT_DOT_DOT: Operator,
        EMBDOC_BEGIN: Comment::Multiline,
        # EMBDOC_END: Comment::Multiline,
        EMBDOC_LINE: Comment::Multiline,
        EMBVAR: Str::Interpol,
        EMBEXPR_BEGIN: Str::Interpol,
        EMBEXPR_END: Str::Interpol,
        EOF: Comment::Preproc,
        EQUAL: Operator,
        EQUAL_EQUAL: Operator,
        EQUAL_GREATER: Operator,
        FLOAT: Literal::Number::Float,
        GLOBAL_VARIABLE: Name::Variable::Global,
        GREATER: Operator,
        GREATER_EQUAL: Operator,
        # HEREDOC_END: Str::Heredoc,
        # HEREDOC_START: Str::Heredoc,
        # IDENTIFIER: Name,
        IGNORED_NEWLINE: Text,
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
        LABEL: Str::Symbol,
        LAMBDA_BEGIN: Punctuation,
        LESS: Operator,
        LESS_LESS: Operator,
        LESS_LESS_EQUAL: Operator,
        METHOD_NAME: Name::Function,
        MINUS: Operator,
        NEWLINE: Text,
        NUMBERED_REFERENCE: Name::Variable::Global,
        PARENTHESIS_LEFT: Punctuation,
        PARENTHESIS_RIGHT: Punctuation,
        PERCENT: Operator,
        PERCENT_EQUAL: Operator,
        PERCENT_LOWER_I: Str::Other,
        PERCENT_LOWER_W: Str::Other,
        PERCENT_LOWER_X: Str::Other, # Str::Backtick ?
        PERCENT_UPPER_I: Str::Other,
        PERCENT_UPPER_W: Str::Other,
        PIPE: Operator,
        PIPE_EQUAL: Operator,
        PIPE_PIPE: Operator,
        PLUS: Operator,
        PLUS_EQUAL: Operator,
        UMINUS: Name::Function,
        UPLUS: Name::Function,
        QUESTION_MARK: Punctuation,
        REGEXP_BEGIN: Str::Regex,
        # REGEXP_END: Str::Regex,
        SEMICOLON: Punctuation,
        SLASH: Operator,
        SLASH_EQUAL: Operator,
        STAR: Operator,
        # STRING_BEGIN delegates to STRING_DELIMETER_TO_ROUGE
        STRING_CONTENT: Str,
        # STRING_END: Str::Other,
        SYMBOL_BEGIN: Str::Symbol,
        WORDS_SEP: Text,
      }

      STRING_DELIMETER_TO_ROUGE = {
        "'" => Str::Single,
        '"' => Str::Double,
        "% " => Str::Other, # this one's wild...
        "%'" => Str::Other, # interpolatable
        "%(" => Str::Other, # interpolatable
        "%q'" => Str::Other, # non-interpolatable
        "%q(" => Str::Other, # non-interpolatable
        "%q[" => Str::Other, # non-interpolatable
        "%Q'" => Str::Other, # interpolatable
        "%Q(" => Str::Other, # interpolatable
      }

      require "prism"

      class LocationVisitor < ::Prism::Visitor
        def initialize(location_starts)
          @location_starts = location_starts
        end

        def visit_call_node(node)
          super

          # a.()
          # CallNode can have no message
          #
          # Checking for call operator location means we only highlight things
          # that are _definitely_ function calls like
          #
          # x.a
          #   ^
          #
          # The x may be a function call, but may also be a local variable
          # (depending on the surrounding context). We _could_ use the context
          # and always get the "right" answer, but maybe blog code snippets
          # would prefer "local" by default instead (hence, checking for .)
          if node.message_loc && node.call_operator_loc
            @location_starts[node.message_loc.start_offset] = Token::Tokens::Name::Function
          end
        end

        def visit_class_node(node)
          super

          name_start_offset = case node.constant_path
          in ::Prism::ConstantReadNode
            node.constant_path.location.start_offset
          in ::Prism::ConstantPathNode
            node.constant_path.name_loc.start_offset
          end

          @location_starts[name_start_offset] = Token::Tokens::Name::Class
        end

        def visit_def_node(node)
          super

          @location_starts[node.name_loc.start_offset] = Token::Tokens::Name::Function
        end

        def visit_module_node(node)
          super

          name_start_offset = case node.constant_path
          in ::Prism::ConstantReadNode
            node.constant_path.location.start_offset
          in ::Prism::ConstantPathNode
            node.constant_path.name_loc.start_offset
          end

          @location_starts[name_start_offset] = Token::Tokens::Name::Namespace
        end
      end

      def stream_tokens(string, &block)
        @last_byte = 0
        @string_type_stack = []
        @token_starts = {}
        @heredoc_queue = []

        ast, values = ::Prism.parse_lex(string).value
        ast.accept(LocationVisitor.new(@token_starts))

        while (token, _ = values.shift) do
          maybe_empty_heredoc_queue(token, &block)

          yield_whitespace_until(token, &block)

          # raise "#{token.type}: #{token.value}" unless PRISM_TO_ROUGE.key? token.type

          case token.type
          when :BACKTICK, :REGEXP_BEGIN,
               :PERCENT_LOWER_I, :PERCENT_LOWER_W, :PERCENT_LOWER_X,
               :PERCENT_UPPER_I, :PERCENT_UPPER_W
            type = PRISM_TO_ROUGE.fetch(token.type)

            @string_type_stack << type

            block.call(type, token.value)
            @last_byte = token.location.end_offset
          when :HEREDOC_START
            block.call(Str::Heredoc, token.value)
            @last_byte = token.location.end_offset

            while (heredoc_part, _ = values.shift) && heredoc_part.type != :HEREDOC_END
              @heredoc_queue << heredoc_part
            end
            @heredoc_queue << heredoc_part
          when :STRING_BEGIN
            type = STRING_DELIMETER_TO_ROUGE.fetch(token.value)

            @string_type_stack << type

            block.call(type, token.value)
            @last_byte = token.location.end_offset
          when :HEREDOC_END, :REGEXP_END, :STRING_END
            stack_type = @string_type_stack.pop

            block.call(stack_type, token.value)
            @last_byte = token.location.end_offset
          when :STRING_CONTENT
            type = @string_type_stack.last

            block.call(type, token.value)
            @last_byte = token.location.end_offset
          when :SYMBOL_BEGIN
            if token.value == ":"
              # :example
              symbol_identifier, _ = values.shift

              block.call(Str::Symbol, "#{token.value}#{symbol_identifier.value}")
              @last_byte = symbol_identifier.location.end_offset
            else
              # :"example"
              type = Str::Symbol

              @string_type_stack << type

              block.call(type, token.value)
              @last_byte = token.location.end_offset
            end
          when :CONSTANT
            type = @token_starts.fetch(token.location.start_offset, Name::Constant)

            block.call(type, token.value)
            @last_byte = token.location.end_offset
          when :IDENTIFIER
            type = @token_starts.fetch(token.location.start_offset, Name)

            block.call(type, token.value)
            @last_byte = token.location.end_offset
          when :COMMENT
            # Keep single line comments as separate tokens instead of grouping
            # them into a single <span> (also no trailing newline inside the <span>)
            block.call(Comment::Single, token.value.strip)
            block.call(Text, +"\n")
            @last_byte = token.location.end_offset
          when :EMBDOC_END
            block.call(Comment::Multiline, token.value.strip)
            block.call(Text, +"\n")
            @last_byte = token.location.end_offset
          when :EOF
            # do nothing?
          else
            yield_token(token, &block)
          end
        end
      end

      private

      def yield_token(token, &block)
        block.call(PRISM_TO_ROUGE.fetch(token.type), token.value)
        @last_byte = token.location.end_offset
      end

      def yield_whitespace_until(token, &block)
        if (missing_spaces = token.location.start_offset - @last_byte) && missing_spaces > 0
          block.call(Text, " " * missing_spaces)
        end
      end

      def maybe_empty_heredoc_queue(token, &block)
        while !@heredoc_queue.empty?
          return unless token.location.start_offset > @heredoc_queue.first.location.start_offset

          while (heredoc_part = @heredoc_queue.shift) && heredoc_part.type != :HEREDOC_END
            type = case heredoc_part.type
            when :STRING_CONTENT
              Str::Heredoc
            when :IDENTIFIER
              Name
            else
              PRISM_TO_ROUGE.fetch(heredoc_part.type)
            end

            block.call(type, heredoc_part.value)
          end

          block.call(Str::Heredoc, heredoc_part.value)
          @last_byte = token.location.end_offset
        end
      end
    end
  end
end
