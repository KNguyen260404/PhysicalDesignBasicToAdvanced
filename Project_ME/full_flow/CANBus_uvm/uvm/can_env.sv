// ============================================================================
// Environment: can_env
// Description: UVM Environment connecting Agent, Scoreboard, and Coverage
// ============================================================================
`ifndef CAN_ENV_SV
`define CAN_ENV_SV

class can_env extends uvm_env;
    `uvm_component_utils(can_env)

    can_agent      agent;
    can_scoreboard scb;
    can_coverage   cov;

    function new(string name = "can_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = can_agent::type_id::create("agent", this);
        scb   = can_scoreboard::type_id::create("scb", this);
        cov   = can_coverage::type_id::create("cov", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.exp_ap.connect(scb.exp_imp);
        agent.obs_ap.connect(scb.obs_imp);
        agent.wt_ap.connect(cov.wt_imp);
        agent.obs_ap.connect(cov.frame_imp);
    endfunction

endclass : can_env

`endif
