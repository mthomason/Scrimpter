# The Scrimpter language

Scrimpter is a small dynamically typed language. This document describes the
syntax and the current semantics of the interpreter.

## Values

| Type | Examples | Notes |
|---|---|---|
| Number | `42`, `3.14`, `.5`, `1e3`, `1.5e-2` | IEEE-754 double |
| String | `"hello"`, `'hello'` | Stored without the surrounding quotes |
| Boolean | `true`, `false` | |
| Null | (no literal) | The value of an undefined variable or a failed numeric operation |

Strings do not decode escape sequences: `"a\"b"` keeps the backslash. A quote
can be doubled inside a string (`"a""b"`, `'a''b'`), but it is also kept
literally. Keep strings simple unless you are prepared for that.

## Comments and whitespace

`//` starts a comment that runs to the end of the line. Spaces, tabs, and
newlines are insignificant.

## Statements

```text
statement  := ';'
            | expression ';'
            | 'var' IDENT '=' expression ';'
            | 'let' IDENT '=' expression ';'
            | IDENT '=' expression ';'
            | 'if' expression block ( 'else' block )?
            | 'while' expression 'do' block
            | 'return' expression ';'

block      := '{' statement* '}'
```

`var` and `let` are currently aliases: both create or replace a variable in the
single global scope. There are no block scopes.

An assignment creates the variable if it does not already exist. Reading an
undefined variable returns null.

`if` and `while` take a block, so `else` is never ambiguous. `while` evaluates
its condition before each iteration; a `return` inside the body leaves the loop
and the enclosing script.

## Expressions

```text
expression := NUMBER | STRING | 'true' | 'false' | IDENT
            | '(' expression ')'
            | '-' expression
            | '|' expression                 // legacy alias for unary minus
            | expression ('+' | '-' | '*' | '/' | comparison) expression
            | expression '.' IDENT '(' ( expression (',' expression)* )? ')'

comparison := '>' | '<' | '<>' | '!=' | '==' | '>=' | '<='
```

Precedence, lowest to highest:

| Level | Operators | Associativity |
|---|---|---|
| 1 | comparisons | left |
| 2 | `+` `-` | left |
| 3 | `*` `/` | left |
| 4 | unary `-`, `\|` | right |
| 5 | `.` method call | left |

Examples:

```text
2 + 3 * 4                       // 14
(2 + 3) * 4                     // 20
-2 * 3                          // -6
2.power(3).round()              // 8
```

The decimal point in a number must be followed by a digit, so `2.power(3)` is
a method call on the number 2, not the malformed number `2.`.

## Semantics

- **The result of a script is its explicit `return` value.** A bare expression
  statement is evaluated but does not become the result. An empty script
  succeeds with a nil result.
- A `return` inside an `if` or `while` propagates out of every enclosing block
  and loop.
- Arithmetic converts booleans to 1 or 0 and strings through a decimal number
  formatter (unparseable strings become 0). Use `.concat(...)` to join strings;
  `"a" + "b"` is numeric 0.
- Arithmetic with null returns null. Division by zero returns null.
- Comparisons require matching types. Values of different types are unequal,
  so `"11" != 11` is true. Strings compare lexicographically. `null` equals
  `null`, and equality also satisfies `<=` and `>=`.
- Numeric built-ins return null when their receiver is null or the result is
  not a number.

## Built-in functions

Functions are called with method syntax and may take an argument list:

| Call | Result |
|---|---|
| `value.concat(a, b, ...)` / `.concatenate(...)` | Receiver plus every argument as a string |
| `value.upper()` | Uppercase string |
| `value.lower()` | Lowercase string |
| `value.power(exponent)` | Receiver raised to the first argument |
| `value.mod(divisor)` | Floating-point remainder by the first argument |
| `value.floor()` | Largest integral value ≤ receiver |
| `value.ceiling()` | Smallest integral value ≥ receiver |
| `value.truncate()` | Receiver truncated toward zero |
| `value.round()` | Receiver rounded to the nearest integer |

An unknown function name evaluates to null. Extra arguments are ignored by the
single-argument functions.

## Errors

Scanner and parser errors are reported through the completion block as an
`NSError` in the `Scrimpter` domain with code 1. The localized description
includes the line and columns where the error was detected, for example:

```text
Unterminated string "abc. at location (1 8 1 11).
syntax error, unexpected end of file at location (1 8 1 8).
```

The completion block is called exactly once, whatever the outcome.

## Current gaps

- No date values, user-defined functions, arrays, or objects.
- No lexical scoping; `let` is not immutable yet.
- No syntax for reading a host data source. The `ScrimpterDataSource` protocol
  and the `ScrimptData` hook are present but unused by the evaluator.
- The engine is single-run: one run has finished before the next starts. Two
  `MADScrimpter` instances must not parse concurrently.
