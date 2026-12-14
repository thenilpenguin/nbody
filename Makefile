ODIN_FLAGS := -error-pos-style:unix

.PHONY: build run

build:
	odin build src $(ODIN_FLAGS)

run:
	odin run src $(ODIN_FLAGS)
