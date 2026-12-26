# Synthesis

## Tool
Yosys 0.33 with ABC technology mapping.

## Synthesis Command
```bash
yosys -p "read_verilog -sv rtl/*.sv; synth -top alu8 -flatten; abc -g AND,NAND,OR,NOR,XOR,XNOR; opt_clean; stat; write_verilog -noattr synthesis/alu8_netlist.v"
```
## Results
- Total mapped cells: 370
- AND: 105
- NAND: 177
- NOR: 17
- NOT: 15
- OR: 44
- XNOR: 7
- XOR: 5
- Area: Not reported in stat.txt.

## Schematic
- alu8_rtl.svg: Yosys RTL schematic.
- alu8_rtl.png: Graphviz PNG schematic.
- alu8_netlist.v: Synthesized gate-level netlist.
- yosys.log: Synthesis log.
- stat.txt: Cell statistics.
