# Building and testing

## Requirements

- macOS 12 or later for the library; macOS 14 or later to run the XCTest
  suite (the test target links XCTest, which is built for 14.0)
- Xcode 15 or later (the project builds for macOS and iOS Simulator)
- For regenerating the parser only: Homebrew `flex` (2.6+) and `bison` (3.0+)

The generated parser and scanner are committed under `Scrimpter/Generated/`,
so a normal build does **not** need flex or bison.

## Build and test

```sh
make build      # libScrimpter.a for macOS
make test       # XCTest suite (73 tests)
make ios        # static library for the iOS Simulator
make check      # regenerate, test, and build for iOS
```

The equivalent raw commands:

```sh
xcodebuild test \
  -project Scrimpter.xcodeproj \
  -scheme Scrimpter \
  -destination 'platform=macOS' \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO
```

Open `Scrimpter.xcodeproj` in Xcode to work interactively. The shared scheme is
`Scrimpter`; its test action runs `ScrimpterTests` on macOS.

## Regenerating the parser and scanner

```sh
brew install flex bison
./scripts/generate.sh
```

Homebrew installs flex and bison as keg-only formulae, so they are not linked
into `/opt/homebrew/bin`. The script looks in
`/opt/homebrew/opt/{flex,bison}/bin` (and `/usr/local/opt` on Intel) before
falling back to `PATH`, so it works even if your shell does not have them.
It also refuses to accept output from a grammar with shift/reduce or
reduce/reduce conflicts.

If you want `flex` and `bison` on your interactive `PATH` too, add:

```sh
export PATH="/opt/homebrew/opt/flex/bin:/opt/homebrew/opt/bison/bin:$PATH"
```

Commit the regenerated files. The CI workflow regenerates before building, so
a grammar change is checked even if the generated files are stale.

## Continuous integration

`.github/workflows/ci.yml` runs on every push and pull request:

1. Install flex and bison with Homebrew.
2. Regenerate the parser and scanner.
3. Run the macOS test suite.
4. Build the library for the iOS Simulator.

The badge at the top of the README reports this workflow.
