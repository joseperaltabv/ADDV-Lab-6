`ifndef MATMUL_APB_SEQUENCE_SVH
`define MATMUL_APB_SEQUENCE_SVH

class matmul_apb_sequence extends
    uvm_sequence #(apb_master_seq_item);

    `uvm_object_utils(matmul_apb_sequence)

    // Matrix base addresses

    bit [9:0] base_a = 0;
    bit [9:0] base_b = 0;
    bit [9:0] base_c = 0;

    // Matrix strides

    bit [7:0] stride_a = 1;
    bit [7:0] stride_b = 1;
    bit [7:0] stride_c = 1;

    // Constructor

    function new(string name = "matmul_apb_sequence");
        super.new(name);
    endfunction


    // APB - WRITE TRANSACTION

    task apb_write(
        input bit [9:0] addr,
        input bit [15:0] data
    );

        apb_master_seq_item tr;

        tr = apb_master_seq_item::type_id::create("tr");

        start_item(tr);

        tr.addr   = addr;
        tr.data   = data;
        tr.apb_tr = apb_master_seq_item::WRITE;
        tr.delay  = 0;

        finish_item(tr);

        `uvm_info("APB_SEQUENCE",
            $sformatf(
                "WRITE Address=%0d Data=0x%04h",
                tr.addr, tr.data
            ),
            UVM_LOW)

        if ($test$plusargs("PRINT_APB_OBJECT"))
            tr.print();

    endtask


    // APB - READ TRANSACTION

    task apb_read(
        input bit [9:0] addr,
        output logic [15:0] data
    );

        apb_master_seq_item tr;

        tr = apb_master_seq_item::type_id::create("tr");

        start_item(tr);

        tr.addr   = addr;
        tr.data   = 0;
        tr.apb_tr = apb_master_seq_item::READ;
        tr.delay  = 0;

        finish_item(tr);

        // Read data returned by the driver

        data = tr.data;

        `uvm_info("APB_SEQUENCE",
            $sformatf(
                "READ Address=%0d Data=0x%04h",
                tr.addr, data
            ),
            UVM_LOW)

        if ($test$plusargs("PRINT_APB_OBJECT"))
            tr.print();

    endtask


    // CONFIGURE AND START MATRIX MULTIPLICATION

    task configure_and_start();

        `uvm_info("APB_SEQUENCE",
            "Configuring matrix base addresses",
            UVM_LOW)

        apb_write(10'd4, {6'b0, base_a});
        apb_write(10'd5, {6'b0, base_b});
        apb_write(10'd6, {6'b0, base_c});

        `uvm_info("APB_SEQUENCE",
            "Configuring matrix strides",
            UVM_LOW)

        apb_write(10'd7, {8'b0, stride_a});
        apb_write(10'd8, {8'b0, stride_b});
        apb_write(10'd9, {8'b0, stride_c});

        // Start multiplication

        apb_write(10'd1, 16'h0001);

        `uvm_info("APB_SEQUENCE",
            "Matrix multiplication started",
            UVM_LOW)

    endtask


    // DONE REGISTER

    task poll_done();

        logic [15:0] status;

        `uvm_info("APB_SEQUENCE",
            "Polling DONE register",
            UVM_LOW)

        for (int attempt = 0; attempt < 100; attempt++) begin

            apb_read(10'd2, status);

            if (status[15] === 1'b1) begin

                `uvm_info("APB_SEQUENCE",
                    "DONE detected: multiplication completed",
                    UVM_LOW)

                return;

            end

        end

        `uvm_fatal("APB_SEQUENCE",
            "Timeout: DONE was not detected")

    endtask


    // MAIN SEQUENCE

    virtual task body();

        `uvm_info("APB_SEQUENCE",
            "Starting 4x4 integer matrix multiplication sequence",
            UVM_LOW)

        configure_and_start();

        poll_done();

        `uvm_info("APB_SEQUENCE",
            "APB sequence completed successfully",
            UVM_LOW)

    endtask

endclass

`endif