INPUT ?= input

JQ = jq -Rrs --argjson part $(1) -f sol.jq $(INPUT)

.PHONY: part1 part2
part1:
	$(call JQ,1)

part2:
	$(call JQ,2)
