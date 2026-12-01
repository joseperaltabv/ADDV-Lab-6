SEED ?= 244

VERBOSITY ?= UVM_MEDIUM

EXTRA_ARGS ?=



VCS = $(VCS_HOME)/bin/vcs



VCS_FLAGS = -full64 -sverilog -timescale=1ns/1ps -ntb_opts uvm -kdb -debug_access+all



INCLUDES = +incdir+vip/common +incdir+vip/master +incdir+memory_agent +incdir+tb



VIP = vip/common/apb_if.sv vip/common/apb_common_pkg.sv vip/master/apb_master_pkg.sv



MEMORY = memory_agent/mem_if.sv memory_agent/mem_pkg.sv



DESIGN = design/matmul_pkg.sv design/matmul.sv design/apb_slave.sv design/matmul_4x4_apb_no_ram.sv



TB = tb/matmul_tb_pkg.sv tb/testbench.sv



.PHONY: all comp run waves clean



all: comp

	./simv +ntb_random_seed=$(SEED) +UVM_VERBOSITY=$(VERBOSITY) $(EXTRA_ARGS) -l simulation.log



comp:

	$(VCS) $(VCS_FLAGS) $(INCLUDES) $(VIP) $(MEMORY) $(DESIGN) $(TB) -top testbench -o simv -l comp.log



run:

	./simv +ntb_random_seed=$(SEED) +UVM_VERBOSITY=$(VERBOSITY) $(EXTRA_ARGS) -l simulation.log



waves:

	$(VERDI_HOME)/bin/verdi -dbdir simv.daidir -ssf lab6_part2.fsdb -nologo &



clean:

	rm -rf simv simv.daidir csrc ucli.key vc_hdrs.h comp.log simulation.log lab6_part2.fsdb verdiLog
