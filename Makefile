ODIN_FLAGS := -error-pos-style:unix

.PHONY: build run test format verify

build:
	odin build src $(ODIN_FLAGS)

run:
	odin run src $(ODIN_FLAGS)

test:
	odin test src $(ODIN_FLAGS)

format:
	odinfmt -w src

verify: build test format
