`ifndef MATMUL_ENV_SVH

`define MATMUL_ENV_SVH



class matmul_env extends uvm_env;



    `uvm_component_utils(matmul_env)





    // APB master agent



    apb_master_agent master_agent;



    apb_master_config master_cfg;





    // Memory slave agents



    mem_agent agent_a;



    mem_agent agent_b;



    mem_agent agent_c;





    // CONSTRUCTOR



    function new(

        string name = "matmul_env",

        uvm_component parent = null

    );



        super.new(name, parent);



    endfunction





    // BUILD PHASE



    virtual function void build_phase(uvm_phase phase);



        super.build_phase(phase);





        // Configure APB master agent



        master_cfg =

            apb_master_config::type_id::create(

                "master_cfg"

            );



        master_cfg.is_active = UVM_ACTIVE;





        // Create APB master agent



        master_agent =

            apb_master_agent::type_id::create(

                "master_agent", this

            );



        master_agent.m_cfg = master_cfg;





        // Configure memory agent A as READ



        uvm_config_db #(mem_mode_e)::set(

            this,

            "agent_a",

            "mode",

            MEM_READ

        );





        // Configure memory agent B as READ



        uvm_config_db #(mem_mode_e)::set(

            this,

            "agent_b",

            "mode",

            MEM_READ

        );





        // Configure memory agent C as WRITE



        uvm_config_db #(mem_mode_e)::set(

            this,

            "agent_c",

            "mode",

            MEM_WRITE

        );





        // Create memory agent A



        agent_a = mem_agent::type_id::create(

            "agent_a", this

        );





        // Create memory agent B



        agent_b = mem_agent::type_id::create(

            "agent_b", this

        );





        // Create memory agent C



        agent_c = mem_agent::type_id::create(

            "agent_c", this

        );





        `uvm_info(

            "MATMUL_ENV",

            "APB master and three memory agents created",

            UVM_LOW

        )



    endfunction



endclass



`endif
