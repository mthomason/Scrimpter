# How Scrimpter works

## Pipeline

```text
script text
   │
   ▼
flex scanner  (Scrimpter/scanner.lm → Generated/scanner.m)
   │  tokens + yylval + yylloc
   ▼
bison parser  (Scrimpter/parser.ym → Generated/parser.m, parser.h)
   │  builds AST nodes only
   ▼
MTAbstractSyntaxTree  (a binary tree)
   │
   ▼
tree-walking evaluator  (-[MTAbstractSyntaxTree evaluate])
   │
   ▼
MADValue (double, string, boolean, null) → completion(result)
```

The parser performs no evaluation. Every grammar action constructs a node.
This is why a `while` statement can no longer hang the parser: the loop lives
in `MTAstNodeFlow` and runs when the AST is evaluated, not while it is parsed.

## Files

| File | Role |
|---|---|
| `scanner.lm` | Token rules, string/number forms, line and column tracking |
| `parser.ym` | Grammar, precedence declarations, AST constructors |
| `MTAbstractSyntaxTree` | Base AST node; wraps `MTTree` |
| `MTAstNode*` | One class per construct (number, string, bool, arithmetic, comparison, flow, assignment, symbol reference, lists, result, built-in call, unary minus) |
| `MADSymbolTable` | Name → `MADSymbol` map for one run |
| `MADSymbolReference` | One occurrence of a name, with file/line/column |
| `MADValue` | Boxed value and conversions |
| `MADScrimpter` | Public entry point; installs the per-run hooks |

## The AST is one binary tree

`MTAbstractSyntaxTree` inherits `MTTree`, which has exactly two children,
`leftNode` and `rightNode`. That single shape is used two ways:

- **Operators and assignments** — left operand/child, right operand/child.
- **Lists** — `MTAstNodeStatementList` and `MTAstNodeExpressionList` hold the
  first element on the left and the rest of the list (another list node, or the
  final element) on the right. A list is therefore a right-leaning tree.

So the statement list and the expression tree are not two separate structures;
they are the same `MTTree` shape used at different levels. The symbol table is
separate again.

### "Two trees or stacks?"

There is **one persistent tree**: the AST. The other things that can look like
a second tree or stack are:

- **Bison's parse stack.** It exists only inside `yyparse`, holds grammar
  symbols, and is discarded before evaluation. No parser code walks it.
- **The symbol table.** It is a dictionary of names to symbols, not a tree and
  not a stack. It exists for name resolution and for diagnostic references.
- **The statement/expression list spine.** It is the right-hand side of the AST
  described above.

The binary-tree encoding of lists is intentional and compact, but it is also
overloaded: a reader has to know whether a node's children are operands or list
elements. A dedicated list node with `first`/`next` would be clearer. That is a
design smell, not a correctness bug.

## Run state

`MADScrimpter` installs process-wide hooks for the duration of one run:

- `ScrimptSymbolReference` — the scanner asks for a `MADSymbolReference`.
- `ScrimptSymbol` / `ScrimptSymbolTable` — name lookup.
- `ScrimptData` — reserved for a host data source (not called yet).
- `Scrimpted` — the completion callback.
- `ScrimptNodes` — the **node arena**.

The node arena exists because bison's C `%union` stores AST pointers as
`__unsafe_unretained`, which does not retain them under ARC. Every node
registers itself with the arena when it is created, and the arena is released
when the run finishes. Without it, nodes can be deallocated between the parser
reduction that creates them and the evaluation that reads them.

The hooks are reset after each run, and sequential runs on one `MADScrimpter`
are safe. The hooks are globals, so concurrent runs are not safe; see the
limitations in the [README](../README.md).

## Return and null

- `MTAstNodeResult.evaluate` wraps its value in a `MADValue` whose type is
  `SCVarableTypeReturn`. Statement lists stop evaluating when they see that
  marker, and `MTAstNodeFlow` propagates it out of `if`/`while`. `sc_return`
  unwraps it for the completion block.
- Undefined variables evaluate to null. Numeric built-ins and division by zero
  produce null rather than NaN.

## Legacy classes

These classes are still in the tree but are not constructed by the current
grammar:

- `MTAstNodeFunctionCallUserDefined` — there is no function-definition syntax.
- `MTAstNodeUniaryMinus` — the grammar uses
  `MTAstNodeFunctionCallEmbeddedUniaryMinus`.
- `MTAstNodeSymbolList` — not produced.
- `MTAstNodeExpression` — the grammar builds concrete expression nodes
  directly; the wrapper is no longer needed.

They are kept for a future feature pass rather than deleted.

## Tests

`ScrimpterTests` covers arithmetic and precedence, comparisons, strings,
comments, variables, built-ins, `if`/`else`, the `while` loop, multi-argument
calls, boolean arithmetic, return propagation, null results, errors, and
sequential reuse of one engine. Run:

```sh
make test
```
