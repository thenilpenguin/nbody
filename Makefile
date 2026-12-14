ODIN_FLAGS := -error-pos-style:unix

.PHONY: build run

build:
	odin build . $(ODIN_FLAGS)

run:
	odin run . $(ODIN_FLAGS)
