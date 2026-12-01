`ifndef MATMUL_ENV_SVH
`define MATMUL_ENV_SVH

class matmul_env extends uvm_env;

    `uvm_component_utils(matmul_env)

    // APB master agent

    apb_master_agent master_agent;

    // APB master configuration

    apb_master_config master_cfg;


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

        // Create configuration object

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


        // Provide configuration to the agent

        master_agent.m_cfg = master_cfg;


        `uvm_info(
            "MATMUL_ENV",
            "APB master agent created and configured",
            UVM_HIGH
        )

    endfunction

endclass

`endif