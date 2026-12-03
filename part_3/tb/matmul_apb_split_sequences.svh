`ifndef MATMUL_APB_SPLIT_SEQUENCES_SVH
`define MATMUL_APB_SPLIT_SEQUENCES_SVH


// APB CONFIG AND START SEQUENCE

class matmul_apb_start_seq extends matmul_apb_sequence;

    `uvm_object_utils(matmul_apb_start_seq)


    function new(string name = "matmul_apb_start_seq");

        super.new(name);

    endfunction


    virtual task body();

        `uvm_info(
            "APB_START_SEQ",
            "Configuring and starting matrix multiplication",
            UVM_LOW
        )

        configure_and_start();

    endtask

endclass


// APB DONE SEQUENCE

class matmul_apb_poll_seq extends matmul_apb_sequence;

    `uvm_object_utils(matmul_apb_poll_seq)


    function new(string name = "matmul_apb_poll_seq");

        super.new(name);

    endfunction


    virtual task body();

        `uvm_info(
            "APB_POLL_SEQ",
            "Waiting for matrix multiplication to complete",
            UVM_LOW
        )

        poll_done();

    endtask

endclass

`endif