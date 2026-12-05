INPUT ?= input

.PHONY: part1 part2
part1:
	awk -v PRESSES=3 -f sol.awk $(INPUT)

part2:
	awk -v PRESSES=0 -v MAXV=9999 -f sol.awk $(INPUT)
