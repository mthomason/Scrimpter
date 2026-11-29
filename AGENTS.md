# Scrimpter Agent Overview

Scrimpter is a small embeddable scripting language written in Objective-C. It
was written in 2014 for the formula element in MAD Designer and extracted into
this standalone repository in November 2026. It is not used by MAD today.

## Layout

| Path | Contents |
|---|---|
| `Scrimpter/` | Library sources: AST nodes, symbol table, `MADValue`, `MADScrimpter`, `parser.ym`, `scanner.lm` |
| `Scrimpter/Generated/` | Generated `parser.m`, `parser.h`, `scanner.m` (committed) |
| `ScrimpterTests/` | XCTest suite |
| `Vendor/MADDataStructures/` | Vendored `MTTree` and `MTPair` (MIT, same author) |
| `docs/` | Language reference, architecture, build instructions |
| `scripts/generate.sh` | Regenerates the parser and scanner |
| `Makefile` | `build`, `test`, `ios`, `generate`, `check`, `clean` |

## Build and test

```sh
make test        # xcodebuild test on macOS
make build       # libScrimpter.a for macOS
make ios         # iOS Simulator build
./scripts/generate.sh   # only after editing parser.ym or scanner.lm
```

`xcodebuild` needs a macOS destination:

```sh
xcodebuild test -project Scrimpter.xcodeproj -scheme Scrimpter \
  -destination 'platform=macOS' -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO
```

The generated files are committed, so flex and bison are only needed when
regenerating. `scripts/generate.sh` finds Homebrew's keg-only tools itself and
fails if the grammar has conflicts. Never hand-edit `Scrimpter/Generated/`.

## Code style

- Four spaces for indentation, as the rest of the 2014 code.
- ARC everywhere. Bison's `%union` uses `__unsafe_unretained`; the run-scoped
  node arena (`ScrimptNodes`) is what keeps those nodes alive. Do not remove it
  without replacing it with an equivalent ownership scheme.
- Limited comments; explain why, not what.
- Mark deliberately unused code with the appropriate clang attribute at the
  declaration (`__attribute__((unused))`, `__unused`, `NS_UNAVAILABLE`).

## Design constraints

- Grammar actions build AST nodes only. Evaluation happens in `-evaluate`.
  This is what keeps a `while` loop from running during parsing.
- A script's result is its explicit `return` value; a bare expression statement
  is evaluated but returns nil.
- The engine's hooks are globals for the duration of one run. Sequential runs
  on one instance are safe; concurrent runs are not.
- Do not add third-party dependencies without recording the license obligation.
  The only vendored code is the MIT-licensed MAD DataStructures subset.

## Testing

`ScrimpterTests` is the regression net. Add a test for every behavior change.
The suite pins arithmetic, precedence, comparisons, strings, variables,
built-ins, `if`/`else`, `while`, multi-argument calls, return propagation, null
results, errors, and reuse of one engine. CI regenerates the parser, runs the
macOS suite, and builds for the iOS Simulator.

## History

The repository was extracted from MAD with `git subtree split --prefix=Scrimpter`
and preserves the original 23 commits. The old `Scrimpter.xcworkspace` was not
carried over: it had no `contents.xcworkspacedata` and opened as an empty
workspace.
