// ============================================================================
// Test: can_base_test
// Description: Two-phase UVM test:
//              1) Run can_weight_load_seq to load 21 tree memories
//              2) Run can_frame_seq to stream CAN frames & verify vs SW Golden
// ============================================================================
`ifndef CAN_BASE_TEST_SV
`define CAN_BASE_TEST_SV

class can_base_test extends uvm_test;
    `uvm_component_utils(can_base_test)

    can_env env;

    function new(string name = "can_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = can_env::type_id::create("env", this);
    endfunction

    virtual task run_phase(uvm_phase phase);
        can_weight_load_seq wt_seq;
        can_frame_seq       frame_seq;

        phase.raise_objection(this);

        // Phase 1: Load weights into internal tree memories
        wt_seq = can_weight_load_seq::type_id::create("wt_seq");
        wt_seq.start(env.agent.sqr);

        // Phase 2: Stream CAN frames and compare DUT vs SW Golden Reference
        frame_seq = can_frame_seq::type_id::create("frame_seq");
        frame_seq.start(env.agent.sqr);

        // Drain cycles
        #100ns;
        phase.drop_objection(this);
    endtask

endclass : can_base_test

`endif
