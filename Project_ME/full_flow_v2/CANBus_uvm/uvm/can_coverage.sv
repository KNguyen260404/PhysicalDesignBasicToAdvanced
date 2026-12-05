// ============================================================================
// Coverage: can_coverage
// Description: Functional coverage collector for Phase 1 (Weight Loading) and
//              Phase 2 (CAN Frame Inference & RF Voting)
// ============================================================================
`ifndef CAN_COVERAGE_SV
`define CAN_COVERAGE_SV

`uvm_analysis_imp_decl(_wt)
`uvm_analysis_imp_decl(_frame)

class can_coverage extends uvm_component;
    `uvm_component_utils(can_coverage)

    uvm_analysis_imp_wt    #(can_seq_item, can_coverage) wt_imp;
    uvm_analysis_imp_frame #(can_seq_item, can_coverage) frame_imp;

    can_seq_item wt_item;
    can_seq_item fr_item;

    // Phase 1: Weight-loading functional coverage
    covergroup cg_weight_load;
        option.per_instance = 1;
        cp_tree_id : coverpoint wt_item.wt_tree_id {
            bins tree[] = {[0:20]};
        }
        cp_node_addr : coverpoint wt_item.wt_addr {
            bins root     = {0};
            bins low_addr = {[1:65]};
            bins mid_addr = {[66:132]};
            bins hi_addr  = {[133:198]};
        }
        cx_tree_addr : cross cp_tree_id, cp_node_addr;
    endgroup : cg_weight_load

    // Phase 2: CAN frame & Random Forest output functional coverage
    covergroup cg_can_frame;
        option.per_instance = 1;
        cp_dlc : coverpoint fr_item.raw_data_length {
            bins dlc[] = {[0:8]};
        }
        cp_arb_id : coverpoint fr_item.arbitration_id {
            bins dos_zero = {0};
            bins low_id   = {[1:255]};
            bins mid_id   = {[256:1023]};
            bins high_id  = {[1024:2047]};
        }
        cp_first_byte : coverpoint fr_item.data_bytes[0] {
            bins zero = {0};
            bins low  = {[1:85]};
            bins mid  = {[86:170]};
            bins high = {[171:255]};
        }
        cp_is_attack : coverpoint fr_item.obs_is_attack {
            bins normal = {1'b0};
            bins attack = {1'b1};
        }
        cp_attack_votes : coverpoint fr_item.obs_attack_votes {
            bins all_normal = {0};
            bins minority   = {[1:10]};
            bins majority   = {[11:15]};
            bins strong_atk = {[16:20]};
            bins unanimous  = {21};
        }
        cp_error : coverpoint fr_item.obs_error {
            bins no_err    = {1'b0};
            ignore_bins err = {1'b1}; // Valid inference expects 0 DUT errors
        }
        cx_dlc_attack : cross cp_dlc, cp_is_attack {
            // Model never classifies DLC=1 or DLC=2 as Normal
            ignore_bins impossible_norm = binsof(cp_dlc) intersect {1, 2} &&
                                          binsof(cp_is_attack) intersect {1'b0};
        }
    endgroup : cg_can_frame

    function new(string name = "can_coverage", uvm_component parent = null);
        super.new(name, parent);
        wt_imp       = new("wt_imp", this);
        frame_imp    = new("frame_imp", this);
        cg_weight_load = new();
        cg_can_frame   = new();
    endfunction

    virtual function void write_wt(can_seq_item item);
        wt_item = item;
        cg_weight_load.sample();
    endfunction

    virtual function void write_frame(can_seq_item item);
        fr_item = item;
        cg_can_frame.sample();
    endfunction

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV_REPORT", "============================================================", UVM_LOW)
        `uvm_info("COV_REPORT", "             FUNCTIONAL COVERAGE SUMMARY                    ", UVM_LOW)
        `uvm_info("COV_REPORT", "============================================================", UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("Phase 1 (Weight Load) Coverage : %6.2f %%", cg_weight_load.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", $sformatf("Phase 2 (CAN Frame)   Coverage : %6.2f %%", cg_can_frame.get_inst_coverage()), UVM_LOW)
        `uvm_info("COV_REPORT", "============================================================", UVM_LOW)
    endfunction

endclass : can_coverage

`endif
