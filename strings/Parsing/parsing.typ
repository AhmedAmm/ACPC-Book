== Bracket Validation and Expression Parsing

=== Balanced brackets

Use a stack when bracket types must be properly nested: push each opening bracket and require each closing bracket to match the latest opener. This catches crossed pairs such as `([)]`, which a balance counter alone misses. Use it for syntax validation and bracket-sequence problems.

=== Arithmetic expression parser

The recursive-descent example evaluates integer expressions with `+`, `-`, `*`, unary signs, parentheses, and whitespace. The grammar separates expression, term, and factor so multiplication binds more tightly than addition. Use this for small expression-evaluation tasks; for a larger grammar, build a tokenizer and an explicit parser.

=== Preconditions and complexity

- Bracket validation accepts only the six bracket characters; other input characters are rejected.
- The parser requires valid input and assumes every intermediate result fits in `long long`. It reports malformed expressions with an exception.
- Both run in $O(n)$ time. The parser uses $O(d)$ call stack for nesting depth `d`.

=== Templates

#raw(read("code.cpp"), lang: "cpp", block: true)
