/*--------------------------------------------------------------
 *  File Name 	: apb_master_driver.svh
 *  Title 		: APB master driver class 	
 *  Author		: sefaveske@gmail.com	
 *  Date		: 08/19/2018
 *
 *               ##     ####   #    #
 *              #  #   #       #    #
 *             #    #   ####   #    #
 *             ######       #  #    #
 *             #    #  #    #   #  #
 *             #    #   ####     ##
 * ------------------------------------------------------------*/


class apb_master_driver extends uvm_driver #(apb_master_seq_item);

    `uvm_component_utils(apb_master_driver)

    virtual apb_if vif;

    apb_master_seq_item m_apb_master_seq_item;

    function new(
        string name = "apb_master_driver",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction


    // BUILD PHASE

    virtual function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db #(virtual apb_if)::get(
                this, "", "apb_vif", vif
            )) begin

            `uvm_fatal(
                "APB_DRIVER",
                "Virtual interface not found"
            )

        end

    endfunction


    // RUN PHASE

    virtual task run_phase(uvm_phase phase);

        super.run_phase(phase);

        init_signals();

        wait_for_reset();

        get_and_drive();

    endtask


    // INITIALIZE APB SIGNALS

    virtual task init_signals();

        vif.PSEL    = 0;
        vif.PENABLE = 0;
        vif.PWRITE  = 0;
        vif.PADDR   = 0;
        vif.PWDATA  = 0;

    endtask


    // WAIT FOR RESET RELEASE

    virtual task wait_for_reset();

        wait(vif.PRESET_N == 1'b1);

        `uvm_info(
            "APB_DRIVER",
            "Reset released",
            UVM_HIGH
        )

    endtask


    // RECEIVE AND DRIVE TRANSACTIONS

    virtual task get_and_drive();

        forever begin

            seq_item_port.get_next_item(
                m_apb_master_seq_item
            );

            repeat (m_apb_master_seq_item.delay)
                @(negedge vif.PCLK);


            // APB SETUP PHASE

            @(negedge vif.PCLK);

            vif.PSEL    = 1'b1;
            vif.PENABLE = 1'b0;

            vif.PADDR = m_apb_master_seq_item.addr;

            vif.PWRITE =
                (m_apb_master_seq_item.apb_tr ==
                 apb_master_seq_item::WRITE);

            if (vif.PWRITE)
                vif.PWDATA = m_apb_master_seq_item.data;
            else
                vif.PWDATA = '0;


            // APB ACCESS PHASE

            @(negedge vif.PCLK);

            vif.PENABLE = 1'b1;


            // WAIT UNTIL SLAVE IS READY

            do begin

                @(posedge vif.PCLK);

            end while (vif.PREADY !== 1'b1);


            // CAPTURE READ DATA

            if (m_apb_master_seq_item.apb_tr ==
                apb_master_seq_item::READ) begin

                m_apb_master_seq_item.data = vif.PRDATA;

            end


            // FINISH APB TRANSFER

            @(negedge vif.PCLK);

            vif.PSEL    = 1'b0;
            vif.PENABLE = 1'b0;
            vif.PWRITE  = 1'b0;


            `uvm_info(
                "APB_DRIVER",
                m_apb_master_seq_item.convert2string(),
                UVM_HIGH
            )


            // NOTIFY SEQUENCER

            seq_item_port.item_done();

        end

    endtask

endclass
