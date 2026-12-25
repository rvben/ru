.EXPORT_ALL_VARIABLES:
.PHONY: build test clean fmt check doc release-major release-minor release-patch run self-update

# Get version from git tag, fallback to last tag + commit hash for dev builds
VERSION := $(shell git describe --tags --always --dirty 2>/dev/null || echo "dev")

build:
	go build -ldflags "-X main.version=${VERSION}" -o bin/ru ./cmd/ru

test:
	go test -v $(TEST_FLAGS) ./...

.PHONY: ci
ci: check
	$(MAKE) test TEST_FLAGS=-short

clean:
	go clean

fmt:
	go fmt ./...

check:
	go vet ./...

doc:
	go doc -all ./...

run:
	go run -ldflags "-X main.version=${VERSION}" cmd/ru/main.go update

self-update:
	go run -ldflags "-X main.version=${VERSION}" cmd/ru/main.go self update

# Releases are cut by vership: it bumps from the latest v* tag, writes the
# changelog, runs the checks, then tags and pushes. The tag push starts the
# release workflow, and the binaries take their version from that tag.
release-patch:
	vership bump patch

release-minor:
	vership bump minor

release-major:
	vership bump major
