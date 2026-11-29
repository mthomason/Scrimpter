# Scrimpter

[![CI](https://github.com/mthomason/Scrimpter/actions/workflows/ci.yml/badge.svg)](https://github.com/mthomason/Scrimpter/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Scrimpter is a small, embeddable scripting language for Objective-C. It has a
flex scanner, a bison LALR(1) parser, an Objective-C AST, a tree-walking
evaluator, and a symbol table. Numbers, strings, booleans, variables,
arithmetic, comparisons, `if`/`else`, `while`, `return`, and a group of
method-style built-in functions are implemented.

It was written in June 2014 for the formula element in MAD Designer and was
never linked into that application. In November 2026 it was extracted from the
MAD repository into this standalone repository, with its full commit history.

> **Status:** the interpreter core builds, has 73 passing tests, and is usable
> as an embedded expression/script engine. It is not a general-purpose
> language yet; see [Limitations](#limitations).

## Quick start

The generated parser and scanner are committed, so the project builds without
flex or bison:

```sh
make test          # build and run the XCTest suite on macOS
make build         # build libScrimpter.a for macOS
make ios           # build for the iOS Simulator
```

To regenerate the parser and scanner after editing the grammar:

```sh
brew install flex bison     # both are keg-only in Homebrew
./scripts/generate.sh
```

`scripts/generate.sh` finds Homebrew's keg-only tools even when they are not on
`PATH`, and refuses to keep output from a grammar with conflicts.

## Usage

```objc
#import <Scrimpter/MADScrimpter.h>

MADScrimpter *engine = [MADScrimpter new];
[engine run:@"var i = 0; while i < 3 do { i = i + 1; } return i;"
 completion:^(BOOL success, id result, NSError *error) {
    // success == YES, result == @3
}];
```

A script's result is its explicit `return` value. A bare expression statement
is evaluated but does not become the result.

```text
var total = 0;
var i = 0;
while i < 5 do {
    total = total + i;
    i = i + 1;
}
return total;                       // 10
```

See [docs/language.md](docs/language.md) for the full syntax reference and
[docs/architecture.md](docs/architecture.md) for how the pieces fit together.

## Layout

| Path | Contents |
|---|---|
| `Scrimpter/` | The library: AST nodes, symbol table, value type, engine, grammar, scanner |
| `Scrimpter/Generated/` | `parser.m`, `parser.h`, and `scanner.m`, generated and committed |
| `ScrimpterTests/` | The XCTest suite |
| `Vendor/MADDataStructures/` | The `MTTree` and `MTPair` types the AST is built on |
| `docs/` | Language reference, architecture, and build documentation |
| `scripts/generate.sh` | Regenerates the parser and scanner |
| `Makefile` | `build`, `test`, `ios`, `generate`, `check`, `clean` |

## Limitations

These are deliberate gaps, not regressions:

- **Global scope only.** A run has one flat symbol table; there are no blocks
  or function scopes. `let` is currently an alias for `var`.
- **No date type.** Values are double, string, boolean, and null.
- **No user-defined functions.** Only the built-in method-style functions are
  callable.
- **No data-source syntax.** The `ScrimpterDataSource` protocol and the
  `ScrimptData` hook exist, but no AST node calls them yet.
- **One run at a time.** The engine uses process-wide hooks while parsing, so
  two `MADScrimpter` instances must not run concurrently. Sequential runs on
  one instance are safe.
- **Strings plus numbers are numeric.** `"a" + "b"` coerces both strings to
  numbers (0); use `.concat(...)` to join strings.

## History

The original 23 commits are preserved. The repository was extracted with
`git subtree split --prefix=Scrimpter` from the MAD repository; the old
`Scrimpter.xcworkspace` was not carried over because it contained no
`contents.xcworkspacedata` and therefore opened as an empty workspace. Open
`Scrimpter.xcodeproj` directly.

MAD itself no longer contains Scrimpter. If its formula element is revived,
Scrimpter can return as an external dependency rather than an in-tree project.

## License

MIT. See [LICENSE](LICENSE) and [NOTICE](NOTICE). The vendored tree and pair
types are the same author's MIT-licensed code from MAD DataStructures.
