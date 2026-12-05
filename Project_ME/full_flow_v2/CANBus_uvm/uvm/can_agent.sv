// ============================================================================
// Agent: can_agent
// Description: Active UVM Agent wrapping Sequencer, Driver, and Monitor
// ============================================================================
`ifndef CAN_AGENT_SV
`define CAN_AGENT_SV

class can_agent extends uvm_agent;
    `uvm_component_utils(can_agent)

    uvm_sequencer #(can_seq_item) sqr;
    can_driver                    drv;
    can_monitor                   mon;

    uvm_analysis_port #(can_seq_item) exp_ap;
    uvm_analysis_port #(can_seq_item) obs_ap;
    uvm_analysis_port #(can_seq_item) wt_ap;

    function new(string name = "can_agent", uvm_component parent = null);
        super.new(name, parent);
        exp_ap = new("exp_ap", this);
        obs_ap = new("obs_ap", this);
        wt_ap  = new("wt_ap", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = uvm_sequencer#(can_seq_item)::type_id::create("sqr", this);
        drv = can_driver::type_id::create("drv", this);
        mon = can_monitor::type_id::create("mon", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
        drv.exp_ap.connect(exp_ap);
        drv.wt_ap.connect(wt_ap);
        mon.obs_ap.connect(obs_ap);
    endfunction

endclass : can_agent

`endif
