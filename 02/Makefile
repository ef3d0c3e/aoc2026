INPUT ?= input

VFLAGS := --binary --timing -O3 --x-assign fast --x-initial fast -Wall -Wno-fatal

PART1_SRC := fsm.sv tb.sv
PART2_SRC := greedy.sv tb2.sv

.PHONY: part1 part2
part1: build/part1/sim
	./build/part1/sim +verilator+quiet +input=$(INPUT)

part2: build/part2/sim
	./build/part2/sim +verilator+quiet +input=$(INPUT)

build/part1/sim: $(PART1_SRC)
	verilator $(VFLAGS) --top-module tb --Mdir build/part1 -o sim $^

build/part2/sim: $(PART2_SRC)
	verilator $(VFLAGS) --top-module tb2 --Mdir build/part2 -o sim $^

.PHONY: icarus1 icarus2
icarus1: $(PART1_SRC)
	mkdir -p build && iverilog -g2012 -s tb -o build/part1.vvp $^
	vvp -n build/part1.vvp +input=$(INPUT)

icarus2: $(PART2_SRC)
	mkdir -p build && iverilog -g2012 -s tb2 -o build/part2.vvp $^
	vvp -n build/part2.vvp +input=$(INPUT)

.PHONY: clean
clean:
	rm -rf build
