INPUT ?= input

M4 = m4 -P -DINPUT=$(INPUT) $(1) sol.m4

.PHONY: part1 part2
part1:
	$(call M4,)

part2:
	$(call M4,-DOFFSET=100000000000000)
