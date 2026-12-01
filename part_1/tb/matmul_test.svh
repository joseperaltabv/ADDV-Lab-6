`ifndef MATMUL_TEST_SVH
`define MATMUL_TEST_SVH

class matmul_test extends uvm_test;

    `uvm_component_utils(matmul_test)

    // Environment

    matmul_env env;

    // APB sequence

    matmul_apb_sequence seq;

    // Virtual interface

    virtual apb_if vif;

    // Events for matrix checking

    uvm_event check_request;
    uvm_event check_complete;


    // CONSTRUCTOR

    function new(
        string name = "matmul_test",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    // BUILD PHASE

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        // Create the environment

        env = matmul_env::type_id::create(
            "env", this
        );


        // Obtain virtual APB interface

        if (!uvm_config_db #(virtual apb_if)::get(
                this, "", "apb_vif", vif
            )) begin

            `uvm_fatal(
                "MATMUL_TEST",
                "Virtual APB interface not found"
            )

        end


        // Obtain the matrix checking events

        check_request =
            uvm_event_pool::get_global(
                "matrix_check_request"
            );

        check_complete =
            uvm_event_pool::get_global(
                "matrix_check_complete"
            );

    endfunction


    // END OF ELABORATION PHASE

    virtual function void end_of_elaboration_phase(
        uvm_phase phase
    );

        super.end_of_elaboration_phase(phase);


        // Debug: topology

        if ($test$plusargs("PRINT_TOPOLOGY"))
            uvm_top.print_topology();


        // Debug: component

        if ($test$plusargs("PRINT_ENV"))
            env.print();

    endfunction


    // RUN PHASE

    virtual task run_phase(uvm_phase phase);

        super.run_phase(phase);


        // Keep the simulation running

        phase.raise_objection(
            this,
            "Starting matrix multiplication test"
        );


        `uvm_info(
            "MATMUL_TEST",
            "Starting 4x4 integer matrix multiplication",
            UVM_LOW
        )


        // Wait for reset release

        wait(vif.PRESET_N === 1'b1);


        // Create the APB sequence

        seq =
            matmul_apb_sequence::type_id::create(
                "seq"
            );


        // Matrix addresses

        seq.base_a = 10'd0;
        seq.base_b = 10'd0;
        seq.base_c = 10'd0;


        // Matrix strides

        seq.stride_a = 8'd1;
        seq.stride_b = 8'd1;
        seq.stride_c = 8'd1;


        // Start the APB sequence

        seq.start(env.master_agent.m_sequencer);


        // Allow final memory operations to complete

        repeat (2) @(negedge vif.PCLK);


        `uvm_info(
            "MATMUL_TEST",
            "APB sequence finished. Checking matrix C.",
            UVM_LOW
        )


        // Request matrix comparison

        check_request.trigger();


        // Wait until checking is complete

        check_complete.wait_on();


        `uvm_info(
            "MATMUL_TEST",
            "Matrix comparison completed",
            UVM_LOW
        )


        // Allow simulation to finish

        phase.drop_objection(
            this,
            "Matrix multiplication test finished"
        );

    endtask

endclass

`endif