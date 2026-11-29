PROJECT = Scrimpter.xcodeproj
SCHEME = Scrimpter
DERIVED = build/DerivedData
DERIVED_IOS = build/DerivedData-iOS

.PHONY: all build test ios generate check clean

all: build

build:
	xcodebuild build -project $(PROJECT) -scheme $(SCHEME) \
		-destination 'platform=macOS' -derivedDataPath $(DERIVED) \
		CODE_SIGNING_ALLOWED=NO

test:
	xcodebuild test -project $(PROJECT) -scheme $(SCHEME) \
		-destination 'platform=macOS' -derivedDataPath $(DERIVED) \
		CODE_SIGNING_ALLOWED=NO

ios:
	xcodebuild build -project $(PROJECT) -scheme $(SCHEME) \
		-destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED_IOS) \
		CODE_SIGNING_ALLOWED=NO

generate:
	./scripts/generate.sh

check: generate test ios

clean:
	rm -rf build
