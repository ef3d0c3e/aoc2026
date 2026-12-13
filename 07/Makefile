INPUT ?= input

NIX = nix eval --raw --file sol.nix --apply 'f: f { part = $(1); input = $(abspath $(INPUT)); }'

.PHONY: part1 part2
part1:
	$(call NIX,1)

part2:
	$(call NIX,2)
