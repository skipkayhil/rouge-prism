# frozen_string_literal: true

class TestRougePrism < RougePrismTestCase
  test "base16 preview" do
    code = <<~'RUBY'
      require "gem"

      string = "base16"
      symbol = :base16
      fixnum = 0
      float  = 0.00
      array  = Array.new
      array  = ['chris', 85]
      hash   = {"test" => "test"}
      regexp = /[abc]/

      # This is a comment
      class Person
        
        attr_accessor :name
        
        def initialize(attributes = {})
          @name = attributes[:name]
        end
        
        def self.greet
          "hello"
        end
      end

      person1 = Person.new(:name => "Chris")
      print Person::greet, " ", person1.name, "\n"
      puts "another #{Person::greet} #{person1.name}"
    RUBY

    assert_tokens(code, [
      ["Name.Function", "require"], # Name.Builtin in Rouge
      ["Text", " "],
      ["Literal.String.Double", "\"gem\""],
      ["Text", "\n\n"],
      ["Name", "string"],
      ["Text", " "],
      ["Operator", "="],
      ["Text", " "],
      ["Literal.String.Double", "\"base16\""],
      ["Text", "\n"],
      ["Name", "symbol"],
      ["Text", " "],
      ["Operator", "="],
      ["Text", " "],
      ["Literal.String.Symbol", ":base16"],
      ["Text", "\n"],
      ["Name", "fixnum"],
      ["Text", " "],
      ["Operator", "="],
      ["Text", " "],
      ["Literal.Number.Integer", "0"],
      ["Text", "\n"],
      ["Name", "float"],
      ["Text", "  "],
      ["Operator", "="],
      ["Text", " "],
      ["Literal.Number.Float", "0.00"],
      ["Text", "\n"],
      ["Name", "array"],
      ["Text", "  "],
      ["Operator", "="],
      ["Text", " "],
      ["Name.Constant", "Array"],
      ["Punctuation", "."],
      ["Name.Function", "new"],
      ["Text", "\n"],
      ["Name", "array"],
      ["Text", "  "],
      ["Operator", "="],
      ["Text", " "],
      ["Punctuation", "["],
      ["Literal.String.Single", "'chris'"],
      ["Punctuation", ","],
      ["Text", " "],
      ["Literal.Number.Integer", "85"],
      ["Punctuation", "]"],
      ["Text", "\n"],
      ["Name", "hash"], # Name.Builtin in Rouge
      ["Text", "   "],
      ["Operator", "="],
      ["Text", " "],
      ["Punctuation", "{"],
      ["Literal.String.Double", "\"test\""],
      ["Text", " "],
      ["Operator", "=>"],
      ["Text", " "],
      ["Literal.String.Double", "\"test\""],
      ["Punctuation", "}"],
      ["Text", "\n"],
      ["Name", "regexp"],
      ["Text", " "],
      ["Operator", "="],
      ["Text", " "],
      ["Literal.String.Regex", "/[abc]/"],
      ["Text", "\n\n"],
      ["Comment.Single", "# This is a comment"],
      ["Text", "\n"],
      ["Keyword", "class"],
      ["Text", " "],
      ["Name.Class", "Person"],
      ["Text", "\n  \n  "],
      ["Name.Function", "attr_accessor"], # Name.Builtin in Rouge
      ["Text", " "],
      ["Literal.String.Symbol", ":name"],
      ["Text", "\n  \n  "],
      ["Keyword", "def"],
      ["Text", " "],
      ["Name.Function", "initialize"],
      ["Punctuation", "("],
      ["Name", "attributes"],
      ["Text", " "],
      ["Operator", "="],
      ["Text", " "],
      ["Punctuation", "{})"],
      ["Text", "\n    "],
      ["Name.Variable.Instance", "@name"],
      ["Text", " "],
      ["Operator", "="],
      ["Text", " "],
      ["Name", "attributes"],
      ["Punctuation", "["],
      ["Literal.String.Symbol", ":name"],
      ["Punctuation", "]"],
      ["Text", "\n  "],
      ["Keyword", "end"],
      ["Text", "\n  \n  "],
      ["Keyword", "def"],
      ["Text", " "],
      ["Keyword", "self"], # Name.Class in Rouge
      ["Punctuation", "."], # Operator in Rouge
      ["Name.Function", "greet"],
      ["Text", "\n    "],
      ["Literal.String.Double", "\"hello\""],
      ["Text", "\n  "],
      ["Keyword", "end"],
      ["Text", "\n"],
      ["Keyword", "end"],
      ["Text", "\n\n"],
      ["Name", "person1"],
      ["Text", " "],
      ["Operator", "="],
      ["Text", " "],
      ["Name.Constant", "Person"],
      ["Punctuation", "."],
      ["Name.Function", "new"],
      ["Punctuation", "("],
      ["Literal.String.Symbol", ":name"],
      ["Text", " "],
      ["Operator", "=>"],
      ["Text", " "],
      ["Literal.String.Double", "\"Chris\""],
      ["Punctuation", ")"],
      ["Text", "\n"],
      ["Name.Function", "print"], # Name.Builtin in Rouge
      ["Text", " "],
      ["Name.Constant", "Person"],
      ["Operator", "::"],
      ["Name.Function", "greet"], # Name in Rouge
      ["Punctuation", ","],
      ["Text", " "],
      ["Literal.String.Double", "\" \""],
      ["Punctuation", ","],
      ["Text", " "],
      ["Name", "person1"],
      ["Punctuation", "."],
      ["Name.Function", "name"],
      ["Punctuation", ","],
      ["Text", " "],
      ["Literal.String.Double", "\"\\n\""], # TODO: highlight escapes in Strings
      # ["Literal.String.Escape", "\\n"],
      # ["Literal.String.Double", "\""],
      ["Text", "\n"],
      ["Name.Function", "puts"], # Name.Builtin in Rouge
      ["Text", " "],
      ["Literal.String.Double", "\"another "],
      ["Literal.String.Interpol", "\#{"],
      ["Name.Constant", "Person"],
      ["Operator", "::"],
      ["Name.Function", "greet"], # Name in Rouge
      ["Literal.String.Interpol", "}"],
      ["Literal.String.Double", " "],
      ["Literal.String.Interpol", "\#{"],
      ["Name", "person1"],
      ["Punctuation", "."],
      ["Name.Function", "name"],
      ["Literal.String.Interpol", "}"],
      ["Literal.String.Double", "\""],
      ["Text", "\n"]
    ])
  end

  test "CallNode" do
    code = <<~RUBY
      foo.bar
    RUBY

    assert_tokens(code, [
      ["Name", "foo"],
      ["Punctuation", "."],
      ["Name.Function", "bar"],
      ["Text", "\n"]
    ])

    code = <<~RUBY
      foo + bar
    RUBY

    assert_tokens(code, [
      ["Name", "foo"],
      ["Text", " "],
      ["Operator", "+"],
      ["Text", " "],
      ["Name", "bar"],
      ["Text", "\n"]
    ])
  end

  test "EMBDOC" do
    code = <<~RUBY
      6
      =begin
      or
      =end
      7
    RUBY

    assert_tokens(code, [
      ["Literal.Number.Integer", "6"],
      ["Text", "\n"],
      ["Comment.Multiline", "=begin\nor\n=end"],
      ["Text", "\n"],
      ["Literal.Number.Integer", "7"],
      ["Text", "\n"]
    ])
  end

  private

  def assert_tokens(code, tokens)
    assert_equal tokens, lexer.new({}).lex(code).to_a.each { |pair| pair[0] = pair[0].qualname }
  end

  def lexer
    Rouge::Prism::Lexer
    # Rouge::Lexers::Ruby
  end
end
