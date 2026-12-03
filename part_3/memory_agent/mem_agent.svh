`ifndef MEM_AGENT_SVH
`define MEM_AGENT_SVH

class mem_agent extends uvm_agent;

    `uvm_component_utils(mem_agent)


    // Components

    mem_driver driver;

    mem_sequencer sequencer;


    // Agent operating mode

    mem_mode_e mode;


    // CONSTRUCTOR

    function new(
        string name = "mem_agent",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    // BUILD PHASE

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);


        // Obtain READ or WRITE configuration

        if (!uvm_config_db #(mem_mode_e)::get(
                this, "", "mode", mode
            )) begin

            `uvm_fatal(
                "MEM_AGENT",
                "Memory agent mode was not configured"
            )

        end


        // Create the driver

        driver = mem_driver::type_id::create(
            "driver", this
        );


        // Create the sequencer

        sequencer = mem_sequencer::type_id::create(
            "sequencer", this
        );


        // Provide the operating mode to driver

        driver.mode = mode;


        `uvm_info(
            "MEM_AGENT",
            $sformatf(
                "Memory agent configured in %s mode",
                mode.name()
            ),
            UVM_LOW
        )

    endfunction


    // CONNECT PHASE

    virtual function void connect_phase(uvm_phase phase);

        super.connect_phase(phase);


        // Connect the driver and the sequencer

        driver.seq_item_port.connect(
            sequencer.seq_item_export
        );

    endfunction

endclass

`endif