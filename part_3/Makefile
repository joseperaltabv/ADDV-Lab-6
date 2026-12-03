SEED ?= 244

VERBOSITY ?= UVM_MEDIUM

EXTRA_ARGS ?=



VCS = $(VCS_HOME)/bin/vcs



VCS_FLAGS = -full64 -sverilog -timescale=1ns/1ps -ntb_opts uvm -kdb -debug_access+all -assert svaext



INCLUDES = +incdir+vip/common +incdir+vip/master +incdir+memory_agent +incdir+tb



VIP = vip/common/apb_if.sv vip/common/apb_common_pkg.sv vip/master/apb_master_pkg.sv



MEMORY = memory_agent/mem_if.sv memory_agent/mem_pkg.sv



DESIGN = design/matmul_pkg.sv design/matmul.sv design/apb_slave.sv design/matmul_4x4_apb_no_ram.sv



ASSERTIONS = assertions/matmul_top_assertions.sv assertions/pe_assertions.sv assertions/assertion_binds.sv



TB = tb/matmul_tb_pkg.sv tb/testbench.sv



VERILATOR ?= verilator



SURFER ?= surfer



UVM_HOME ?= $(HOME)/ADDV-labs/UVM



UVM_PKG ?= $(UVM_HOME)/uvm_pkg_all_v2020_3_1_nodpi.svh



WAVE_FILE = waves.vcd



SURFER_CMDS = surfer_signals.txt



.PHONY: all comp run waves verilator surfer clean



all: comp

	./simv +ntb_random_seed=$(SEED) +UVM_VERBOSITY=$(VERBOSITY) $(EXTRA_ARGS) -l simulation.log



comp:

	$(VCS) $(VCS_FLAGS) $(INCLUDES) $(VIP) $(MEMORY) $(DESIGN) $(ASSERTIONS) $(TB) -top testbench -o simv -l comp.log



run:

	./simv +ntb_random_seed=$(SEED) +UVM_VERBOSITY=$(VERBOSITY) $(EXTRA_ARGS) -l simulation.log



waves:

	$(VERDI_HOME)/bin/verdi -dbdir simv.daidir -ssf lab6_part3.fsdb -nologo &



verilator:

	$(VERILATOR) -Wno-fatal -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC --assert --sv -j 4 --timescale 1ns/1ps \
	+incdir+$(UVM_HOME) +define+UVM_NO_DPI $(INCLUDES) \
	$(UVM_PKG) $(VIP) $(MEMORY) $(DESIGN) $(ASSERTIONS) $(TB) --top-module testbench --binary --trace

	./obj_dir/Vtestbench +verilator+seed+$(SEED) +verilator+error+limit+100 +UVM_VERBOSITY=$(VERBOSITY) $(EXTRA_ARGS)



surfer:

	$(SURFER) $(WAVE_FILE) --command-file $(SURFER_CMDS)



clean:

	rm -rf simv simv.daidir csrc ucli.key vc_hdrs.h comp.log simulation.log lab6_part3.fsdb verdiLog obj_dir $(WAVE_FILE)
