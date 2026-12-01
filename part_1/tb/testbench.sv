`timescale 1ns/1ps

module testbench;

    import uvm_pkg::*;
    import matmul_tb_pkg::*;

    `include "uvm_macros.svh"

    // Clock and reset

    bit clk = 0;
    bit reset_n = 0;

    always #10 clk = ~clk;


    // Expected matrix C

    logic [31:0] expected_c [0:3];

    int errors = 0;


    // Events for the UVM test

    uvm_event check_request;
    uvm_event check_complete;


    // APB interface

    apb_if apb_vif(clk, reset_n);


    // DUT instantiation

    matrix_multiplication_4x4_apb dut (

        .PCLK(clk),
        .PRESETn(reset_n),

        .PADDR(apb_vif.PADDR),
        .PWRITE(apb_vif.PWRITE),
        .PSEL(apb_vif.PSEL),
        .PENABLE(apb_vif.PENABLE),

        .PWDATA(apb_vif.PWDATA),
        .PRDATA(apb_vif.PRDATA),
        .PREADY(apb_vif.PREADY),

        .bram_addr_a_ext('0),
        .bram_wdata_a_ext('0),
        .bram_we_a_ext('0),
        .bram_rdata_a_ext(),

        .bram_addr_b_ext('0),
        .bram_wdata_b_ext('0),
        .bram_we_b_ext('0),
        .bram_rdata_b_ext(),

        .bram_addr_c_ext('0),
        .bram_wdata_c_ext('0),
        .bram_we_c_ext('0),
        .bram_rdata_c_ext()

    );


    // INITIALIZE MATRICES AND RELEASE RESET

    initial begin

        reset_n = 0;


        // Matrix A

        dut.matrix_A.ram[0] = 32'h09050308;
        dut.matrix_A.ram[1] = 32'h01020304;
        dut.matrix_A.ram[2] = 32'h00010306;
        dut.matrix_A.ram[3] = 32'h05060708;


        // Matrix B

        dut.matrix_B.ram[0] = 32'h00030101;
        dut.matrix_B.ram[1] = 32'h03040100;
        dut.matrix_B.ram[2] = 32'h01030503;
        dut.matrix_B.ram[3] = 32'h02030609;


        // Expected matrix C

        expected_c[0] = 32'h363E4B62;
        expected_c[1] = 32'h28303F5A;
        expected_c[2] = 32'h2E2C3352;
        expected_c[3] = 32'h0D131A22;


        $display("[TB] Matrix A initialized");
        $display("[TB] Matrix B initialized");


        // Release reset after three clock cycles

        repeat (3) @(negedge clk);

        reset_n = 1;

        $display("[TB] Reset released");

    end


    // CONFIGURE AND START THE UVM

    initial begin

        uvm_config_db #(virtual apb_if)::set(
            null,
            "*",
            "apb_vif",
            apb_vif
        );

        run_test("matmul_test");

    end


    // MATRIX C CHECKER

    initial begin

        check_request =
            uvm_event_pool::get_global(
                "matrix_check_request"
            );

        check_complete =
            uvm_event_pool::get_global(
                "matrix_check_complete"
            );


        // Wait until the UVM test requests the checking

        check_request.wait_on();


        $display("---------------------------------------");
        $display("4x4 UVM APB MATRIX MULTIPLICATION");
        $display("MATRIX C COMPARISON");
        $display("---------------------------------------");


        // Compare all four output memory words

        for (int i = 0; i < 4; i++) begin

            $display(
                "C RAM[%0d] = %08h Expected = %08h",
                i,
                dut.matrix_C.ram[i],
                expected_c[i]
            );

            if (dut.matrix_C.ram[i] !== expected_c[i]) begin

                errors++;

                `uvm_error(
                    "MATRIX_CHECK",
                    $sformatf(
                        "Mismatch at C RAM address %0d",
                        i
                    )
                )

            end

        end


        // Result summary

        $display("---------------------------------------");
        $display("Matrix elements checked: 16");
        $display("Mismatched memory words: %0d", errors);
        $display("---------------------------------------");


        if (errors == 0) begin

            `uvm_info(
                "MATRIX_CHECK",
                "UVM APB MATRIX TEST PASSED",
                UVM_LOW
            )

        end
        else begin

            `uvm_fatal(
                "MATRIX_CHECK",
                "UVM APB MATRIX TEST FAILED"
            )

        end


        // Notify UVM test that checking is complete

        check_complete.trigger();

    end


    // TIMEOUT

    initial begin

        #20000;

        `uvm_fatal(
            "TIMEOUT",
            "Simulation did not complete"
        )

    end


    // WAVEFORM

    initial begin

        $fsdbDumpfile("lab6_part1.fsdb");

        $fsdbDumpvars(0, testbench, "+all");

        $fsdbDumpMDA();

    end

endmodule
