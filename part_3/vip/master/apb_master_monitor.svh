/*--------------------------------------------------------------
 *  File Name 	: apb_master_monitor.svh
 *  Title 		: APB master monitor class 
 *  Author		: sefaveske@gmail.com	
 *  Date		: 08/19/2018
 *  
 *
 *               ##     ####   #    #
 *              #  #   #       #    #
 *             #    #   ####   #    #
 *             ######       #  #    #
 *             #    #  #    #   #  #
 *             #    #   ####     ##
 * ------------------------------------------------------------*/

`ifndef _APB_MASTER_MONITOR_
`define _APB_MASTER_MONITOR_

class apb_master_monitor extends uvm_monitor;

    `uvm_component_utils(apb_master_monitor)

    virtual apb_if vif;

    uvm_analysis_port #(apb_master_seq_item) ap;

    apb_master_seq_item tr;


    // FUNCTIONAL COVERAGE

    covergroup apb_cov;

        OPCODE: coverpoint tr.apb_tr {

            bins WRITE = {1};
            bins READ  = {0};

        }

    endgroup


    // CONSTRUCTOR

    function new(string name, uvm_component parent);

        super.new(name, parent);

        ap = new("ap", this);

        apb_cov = new();

    endfunction


    // BUILD PHASE

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(virtual apb_if)::get(
                this, "", "apb_vif", vif
            )) begin

            `uvm_fatal(
                "APB_MONITOR",
                "Virtual interface not found"
            )

        end

    endfunction


    // RUN PHASE

    virtual task run_phase(uvm_phase phase);

        forever begin

            @(posedge vif.PCLK);

            if (vif.PRESET_N &&
                vif.PSEL &&
                vif.PENABLE &&
                vif.PREADY) begin

                tr = apb_master_seq_item::type_id::create(
                    "tr", this
                );

                tr.addr = vif.PADDR;

                if (vif.PWRITE) begin

                    tr.apb_tr = apb_master_seq_item::WRITE;

                    tr.data = vif.PWDATA;

                end
                else begin

                    tr.apb_tr = apb_master_seq_item::READ;

                    tr.data = vif.PRDATA;

                end

                `uvm_info(
                    "APB_MONITOR",
                    tr.convert2string(),
                    UVM_HIGH
                )

                apb_cov.sample();

                ap.write(tr);

            end

        end

    endtask

endclass

`endif