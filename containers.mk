# containers.mk - run every build, test and lint step inside the toolchain container.
#
# Include it from the project Makefile and override the variables for the
# language (see references/toolchain-containers.md), for example:
#
#   DEV_IMAGE    := docker.io/library/golang:1.25-bookworm
#   CACHE_VOLUME := devk-go-cache
#   CACHE_ENV    := -e GOCACHE=/cache/build -e GOMODCACHE=/cache/mod
#   include containers.mk
#
#   test: ; $(RUN) go test -race -coverprofile=coverage.out ./...
#
# Requires only podman (and podman-compose for the services targets) on the host.

PODMAN        ?= podman
PROJECT       ?= $(notdir $(CURDIR))
DEV_IMAGE     ?= docker.io/library/debian:bookworm-slim
DEV_FILE      ?= Containerfile.dev
DEV_TAG       ?= localhost/$(PROJECT)-dev
CACHE_VOLUME  ?= devk-$(PROJECT)-cache
CACHE_ENV     ?=
EXTRA_ARGS    ?=
COMPOSE_NET   ?= $(PROJECT)_default

# A Containerfile.dev, when present, replaces DEV_IMAGE with a locally built image
# tagged with the hash of the file: a clean clone builds it on first use and any
# change to the file builds a new tag, so no target needs a dependency on it.
DEV_HASH   = $(shell sha256sum $(DEV_FILE) 2>/dev/null | cut -c1-12)
DEV_IMAGE_TAG = $(DEV_TAG):$(DEV_HASH)
IMAGE      = $(if $(wildcard $(DEV_FILE)),$(DEV_IMAGE_TAG),$(DEV_IMAGE))
ENSURE_DEV = $(if $(wildcard $(DEV_FILE)),$(PODMAN) image exists $(DEV_IMAGE_TAG) \
	|| $(PODMAN) build -q -f $(DEV_FILE) -t $(DEV_IMAGE_TAG) . >/dev/null &&)

# Join the compose network only when the services are up.
NET_ARG = $(shell $(PODMAN) network exists $(COMPOSE_NET) 2>/dev/null && echo --network $(COMPOSE_NET))

# Allocate a TTY only for interactive use.
TTY_ARG = $(shell [ -t 0 ] && echo -it)

# --userns=keep-id sets the user's home to the working directory (/src), so
# tools writing to $HOME (Go telemetry, linters) would litter the source tree:
# HOME is the cache volume root instead: it always exists and is owned by the
# container user (:U). CACHE_ENV may override it.
RUN = $(ENSURE_DEV) $(PODMAN) run --rm $(TTY_ARG) --userns=keep-id \
	-v "$(CURDIR)":/src:Z -w /src \
	-v $(CACHE_VOLUME):/cache:U -e HOME=/cache $(CACHE_ENV) \
	$(NET_ARG) $(EXTRA_ARGS) $(IMAGE)

.PHONY: dev-image shell services-up services-down services-logs

## dev-image: (re)build the development image now, with build output (optional: RUN builds it on demand)
dev-image:
	@if [ -f "$(DEV_FILE)" ]; then $(PODMAN) build -f $(DEV_FILE) -t $(DEV_IMAGE_TAG) .; \
	else echo "no $(DEV_FILE): using $(DEV_IMAGE)"; fi

## shell: interactive shell in the toolchain container
shell:
	$(RUN) bash

## services-up: start local services (up -d does not wait: check health with podman ps)
services-up:
	$(PODMAN) compose up -d

## services-down: stop local services (data volumes are kept)
services-down:
	$(PODMAN) compose down

## services-logs: follow the services' logs
services-logs:
	$(PODMAN) compose logs -f
