`ifndef MATMUL_TEST_SVH

`define MATMUL_TEST_SVH



class matmul_test extends uvm_test;



    `uvm_component_utils(matmul_test)





    // Enviornment



    matmul_env env;





    // Randomized input matrices



    rand bit [7:0] matrix_a [4][4];



    rand bit [7:0] matrix_b [4][4];





    // Expected result matrix



    bit [7:0] expected_c [4][4];





    // Virtual APB interface



    virtual apb_if vif;





    // APB sequences



    matmul_apb_start_seq start_seq;



    matmul_apb_poll_seq poll_seq;





    // Memory slave sequences



    mem_sequence seq_a;



    mem_sequence seq_b;



    mem_sequence seq_c;





    // Test control



    bit models_ready = 0;



    int errors = 0;





    // MATRIX RANDOMIZATION CONSTRAINTS



    constraint c_matrix_values {



        foreach (matrix_a[i,j])

            matrix_a[i][j] inside {[0:7]};



        foreach (matrix_b[i,j])

            matrix_b[i][j] inside {[0:7]};



    }





    // CONSTRUCTOR



    function new(

        string name = "matmul_test",

        uvm_component parent = null

    );



        super.new(name, parent);



    endfunction





    // CALCULATE EXPECTED MATRIX C



    function void calculate_expected_c();



        int unsigned sum;



        for (int i = 0; i < 4; i++) begin



            for (int j = 0; j < 4; j++) begin



                sum = 0;



                for (int k = 0; k < 4; k++) begin



                    sum += matrix_a[i][k] *

                           matrix_b[k][j];



                end



                expected_c[i][j] = sum[7:0];



            end



        end



    endfunction





    // PRINT INPUT AND EXPECTED MATRICES



    function void print_matrices();



        $display("--------------------------------");

        $display("RANDOMIZED MATRIX A");

        $display("--------------------------------");



        for (int i = 0; i < 4; i++)



            $display("%4d %4d %4d %4d",

                matrix_a[i][0],

                matrix_a[i][1],

                matrix_a[i][2],

                matrix_a[i][3]);





        $display("--------------------------------");

        $display("RANDOMIZED MATRIX B");

        $display("--------------------------------");



        for (int i = 0; i < 4; i++)



            $display("%4d %4d %4d %4d",

                matrix_b[i][0],

                matrix_b[i][1],

                matrix_b[i][2],

                matrix_b[i][3]);





        $display("--------------------------------");

        $display("EXPECTED MATRIX C");

        $display("--------------------------------");



        for (int i = 0; i < 4; i++)



            $display("%4d %4d %4d %4d",

                expected_c[i][0],

                expected_c[i][1],

                expected_c[i][2],

                expected_c[i][3]);



    endfunction





    // BUILD PHASE



    virtual function void build_phase(

        uvm_phase phase

    );



        super.build_phase(phase);





        // Create environment



        env = matmul_env::type_id::create(

            "env", this

        );





        // Obtain APB virtual interface



        if (!uvm_config_db #(virtual apb_if)::get(

                this, "", "apb_vif", vif

            )) begin



            `uvm_fatal(

                "MATMUL_TEST",

                "APB virtual interface not found"

            )



        end





        // Randomize matrices A and B

`ifdef VERILATOR

        // Under this simulator, randomize() constraints need an external
        // SAT solver (z3), which Apporto does not have. Fill the matrices
        // with $urandom_range over the same 0..7 range instead.

        foreach (matrix_a[i,j])
            matrix_a[i][j] = $urandom_range(7);

        foreach (matrix_b[i,j])
            matrix_b[i][j] = $urandom_range(7);

`else

        if (!this.randomize()) begin



            `uvm_fatal(

                "MATMUL_TEST",

                "Matrix randomization failed"

            )



        end

`endif

        // Calculate reference result



        calculate_expected_c();



        print_matrices();





        `uvm_info(

            "MATMUL_TEST",

            "Matrices randomized successfully",

            UVM_LOW

        )



    endfunction





    // CONFIGURE PHASE



    virtual task configure_phase(

        uvm_phase phase

    );



        super.configure_phase(phase);



        phase.raise_objection(this);





        // Initialize memory models



        for (int addr = 0; addr < 1024; addr++) begin



            env.agent_a.driver.mem_model[addr] = '0;



            env.agent_b.driver.mem_model[addr] = '0;



            env.agent_c.driver.mem_model[addr] = 'x;



            env.agent_c.driver.writes_per_addr[addr] = 0;



        end





        // Matrix A: store one column per word



        for (int j = 0; j < 4; j++) begin



            for (int i = 0; i < 4; i++) begin



                env.agent_a.driver.mem_model[j]

                    [8*i +: 8] = matrix_a[i][j];



            end



        end





        // Matrix B: store one row per word



        for (int i = 0; i < 4; i++) begin



            for (int j = 0; j < 4; j++) begin



                env.agent_b.driver.mem_model[i]

                    [8*j +: 8] = matrix_b[i][j];



            end



        end





        // Print initialized memory words



        for (int addr = 0; addr < 4; addr++) begin



            `uvm_info(

                "MEM_INIT",

                $sformatf(

                    "Address=%0d A=0x%08h B=0x%08h",

                    addr,

                    env.agent_a.driver.mem_model[addr],

                    env.agent_b.driver.mem_model[addr]

                ),

                UVM_LOW

            )



        end





        // Notify run phase that models are ready



        models_ready = 1;





        `uvm_info(

            "MATMUL_TEST",

            "Memory models initialized successfully",

            UVM_LOW

        )



        phase.drop_objection(this);



    endtask





    // CHECK MATRIX C



    function void check_matrix_c();



        logic [7:0] actual_c [4][4];



        logic [31:0] expected_word;





        $display("--------------------------------");

        $display("MATRIX C COMPARISON");

        $display("--------------------------------");





        for (int j = 0; j < 4; j++) begin



            expected_word = '0;





            // Verify that the DUT wrote this address



            if (env.agent_c.driver.writes_per_addr[j]

                == 0) begin



                errors++;



                `uvm_error(

                    "MATRIX_CHECK",

                    $sformatf(

                        "No write received at address %0d",

                        j

                    )

                )



            end





            // Unpack and compare each matrix element



            for (int i = 0; i < 4; i++) begin



                actual_c[i][j] =

                    env.agent_c.driver.mem_model[j]

                    [8*i +: 8];



                expected_word[8*i +: 8] =

                    expected_c[i][j];





                if (actual_c[i][j] !==

                    expected_c[i][j]) begin



                    errors++;



                    `uvm_error(

                        "MATRIX_CHECK",

                        $sformatf(

                            "C[%0d][%0d]: Actual=%0d Expected=%0d",

                            i, j,

                            actual_c[i][j],

                            expected_c[i][j]

                        )

                    )



                end



            end





            $display(

                "C MEM[%0d] = %08h Expected = %08h",

                j,

                env.agent_c.driver.mem_model[j],

                expected_word

            );



        end





        // Print actual output matrix



        $display("--------------------------------");

        $display("ACTUAL MATRIX C");

        $display("--------------------------------");



        for (int i = 0; i < 4; i++)



            $display("%4d %4d %4d %4d",

                actual_c[i][0],

                actual_c[i][1],

                actual_c[i][2],

                actual_c[i][3]);





        // Test summary



        $display("--------------------------------");

        $display("Matrix elements checked: 16");

        $display("Agent A reads: %0d",

            env.agent_a.driver.read_count);

        $display("Agent B reads: %0d",

            env.agent_b.driver.read_count);

        $display("Agent C writes: %0d",

            env.agent_c.driver.write_count);

        $display("Check errors: %0d", errors);

        $display("--------------------------------");





        if (errors == 0) begin



            `uvm_info(

                "MATRIX_CHECK",

                "PART 3 MATRIX MULTIPLICATION TEST PASSED",

                UVM_LOW

            )



        end



        else begin



            `uvm_error(

                "MATRIX_CHECK",

                "PART 3 MATRIX MULTIPLICATION TEST FAILED"

            )



        end



    endfunction





    // RUN PHASE



    virtual task run_phase(

        uvm_phase phase

    );



        super.run_phase(phase);





        phase.raise_objection(this);





        // Wait for memory initialization and reset



        wait(models_ready == 1'b1);



        wait(vif.PRESET_N === 1'b1);





        // Create memory sequences



        seq_a = mem_sequence::type_id::create(

            "seq_a"

        );



        seq_b = mem_sequence::type_id::create(

            "seq_b"

        );



        seq_c = mem_sequence::type_id::create(

            "seq_c"

        );





        // Create APB sequences



        start_seq =

            matmul_apb_start_seq::type_id::create(

                "start_seq"

            );



        poll_seq =

            matmul_apb_poll_seq::type_id::create(

                "poll_seq"

            );





        // Configure base addresses and strides



        start_seq.base_a = 10'd0;

        start_seq.base_b = 10'd0;

        start_seq.base_c = 10'd0;



        start_seq.stride_a = 8'd1;

        start_seq.stride_b = 8'd1;

        start_seq.stride_c = 8'd1;





        // Start infinite memory slave sequences



        fork



            seq_a.start(env.agent_a.sequencer);



            seq_b.start(env.agent_b.sequencer);



            seq_c.start(env.agent_c.sequencer);



        join_none





        // Give memory sequences time to start



        repeat (2) @(negedge vif.PCLK);





        `uvm_info(

            "MATMUL_TEST",

            "Three memory slave sequences started",

            UVM_LOW

        )





        // Configure DUT and start multiplication



        start_seq.start(

            env.master_agent.m_sequencer

        );





        // Poll DONE register



        poll_seq.start(

            env.master_agent.m_sequencer

        );





        // Allow final memory writes to complete



        repeat (2) @(negedge vif.PCLK);





        // Automatically verify matrix C



        check_matrix_c();





        // Allow UVM to finish the simulation



        phase.drop_objection(this);



    endtask



endclass



`endif
