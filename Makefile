GHDL ?= ghdl
FLAGS = --std=08
SOURCES = src/components/div_freq1hz.vhd src/components/CtrlLogic.vhd src/components/Contador.vhd src/components/Bin2BCD.vhd src/components/Dec7seg.vhd src/components/maq_refri.vhd
TB = src/sim/maq_refri_tb.vhd

.PHONY: test clean
test:
	mkdir -p build
	$(GHDL) -a $(FLAGS) --workdir=build $(SOURCES) $(TB)
	$(GHDL) -e $(FLAGS) --workdir=build maq_refri_tb
	$(GHDL) -r $(FLAGS) --workdir=build maq_refri_tb --assert-level=error --wave=build/maq_refri_tb.ghw

clean:
	rm -rf build maq_refri_tb
