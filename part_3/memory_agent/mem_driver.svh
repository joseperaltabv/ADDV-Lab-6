`ifndef MEM_DRIVER_SVH
`define MEM_DRIVER_SVH

class mem_driver extends uvm_driver #(mem_seq_item);

    `uvm_component_utils(mem_driver)


    // Virtual memory interface

    virtual mem_if vif;


    // Agent operating mode

    mem_mode_e mode;


    // Internal memory model

    logic [`MEM_DATA_WIDTH-1:0]
        mem_model [0:`MEM_DEPTH-1];


    // Transaction counters

    int unsigned read_count = 0;
    int unsigned write_count = 0;

    int unsigned writes_per_addr [0:`MEM_DEPTH-1];


    // CONSTRUCTOR

    function new(
        string name = "mem_driver",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    // BUILD PHASE

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);


        // Obtain the virtual interface

        if (!uvm_config_db #(virtual mem_if)::get(
                this, "", "mem_vif", vif
            )) begin

            `uvm_fatal(
                "MEM_DRIVER",
                "Virtual memory interface not found"
            )

        end

    endfunction


    // INTERFACE SIGNALS

    virtual task init_signals();

        if (mode == MEM_READ)
            vif.data <= '0;

    endtask


    // WAIT FOR RESET TO RELEASE

    virtual task wait_for_reset();

        wait(vif.reset === 1'b0);

        `uvm_info(
            "MEM_DRIVER",
            $sformatf("Reset released. Mode=%s",
                      mode.name()),
            UVM_HIGH
        )

    endtask


    // GET AND DRIVE THE TRANSACTIONS

    virtual task get_and_drive();

        mem_seq_item tr;

        forever begin

            // Obtain a transaction from the
            // infinite slave sequence

            seq_item_port.get_next_item(tr);


            // Wait for a valid memory request

            do begin

                @(posedge vif.clk);

            end while (
                vif.reset !== 1'b0 ||
                vif.enable !== 1'b1
            );


            // Capture requested address

            tr.addr = vif.addr;
            tr.dir  = mode;


            // READ Matrix A or B

            if (mode == MEM_READ) begin

                tr.data = mem_model[tr.addr];

                // Synchronous memory response

                vif.data <= tr.data;

                read_count++;

                `uvm_info(
                    "MEM_READ",
                    $sformatf(
                        "Address=%0d Data=0x%08h",
                        tr.addr, tr.data
                    ),
                    UVM_MEDIUM
                )

            end


            // WRITE Matrix C

            else begin

                tr.data = vif.data;

                mem_model[tr.addr] = tr.data;

                write_count++;

                writes_per_addr[tr.addr]++;

                `uvm_info(
                    "MEM_WRITE",
                    $sformatf(
                        "Address=%0d Data=0x%08h",
                        tr.addr, tr.data
                    ),
                    UVM_MEDIUM
                )

            end


            // Complete transaction

            seq_item_port.item_done();

        end

    endtask


    // RUN PHASE

    virtual task run_phase(uvm_phase phase);

        super.run_phase(phase);

        init_signals();

        wait_for_reset();

        get_and_drive();

    endtask


    // REPORT PHASE

    virtual function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info(
            "MEM_SUMMARY",
            $sformatf(
                "Mode=%s Reads=%0d Writes=%0d",
                mode.name(),
                read_count,
                write_count
            ),
            UVM_LOW
        )

    endfunction

endclass

`endif