// ============================================================================
// Scoreboard: can_scoreboard
// Description: Compares DUT classification results against Software Golden
//              Reference and prints detailed verification proof report
// ============================================================================
`ifndef CAN_SCOREBOARD_SV
`define CAN_SCOREBOARD_SV

`uvm_analysis_imp_decl(_exp)
`uvm_analysis_imp_decl(_obs)

class can_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(can_scoreboard)

    uvm_analysis_imp_exp #(can_seq_item, can_scoreboard) exp_imp;
    uvm_analysis_imp_obs #(can_seq_item, can_scoreboard) obs_imp;

    can_seq_item exp_q[$];

    int total_frames     = 0;
    int label_matches    = 0;
    int vote_matches     = 0;
    int label_mismatches = 0;
    int dut_errors       = 0;
    int total_cycles     = 0;
    int min_cycles       = 999999;
    int max_cycles       = 0;

    function new(string name = "can_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        exp_imp = new("exp_imp", this);
        obs_imp = new("obs_imp", this);
    endfunction

    virtual function void write_exp(can_seq_item item);
        exp_q.push_back(item);
    endfunction

    virtual function void write_obs(can_seq_item obs);
        can_seq_item exp;

        if (exp_q.size() == 0) begin
            `uvm_error("SCB", "Received DUT output without corresponding expected item!")
            return;
        end

        exp = exp_q.pop_front();
        total_frames++;
        total_cycles += obs.obs_ipcore_cycles;
        if (obs.obs_ipcore_cycles < min_cycles) min_cycles = obs.obs_ipcore_cycles;
        if (obs.obs_ipcore_cycles > max_cycles) max_cycles = obs.obs_ipcore_cycles;

        if (obs.obs_error) begin
            dut_errors++;
            `uvm_error("SCB", $sformatf("[Frame %0d] DUT asserted error=1! ID=0x%03h",
                                        total_frames, obs.arbitration_id))
        end

        if (obs.obs_is_attack === exp.exp_is_attack) begin
            label_matches++;
            if (obs.obs_attack_votes === exp.exp_attack_votes &&
                obs.obs_normal_votes === exp.exp_normal_votes) begin
                vote_matches++;
                if (total_frames <= 20 || (total_frames % 50) == 0) begin
                    `uvm_info("SCB", $sformatf("[PASS-EXACT] Frame %3d | TS=%0d ID=0x%03h DLC=%0d | SW=%0b (%2d/%2d) == DUT=%0b (%2d/%2d) | Lat=%0d cyc",
                        total_frames, obs.timestamp_us, obs.arbitration_id, obs.raw_data_length,
                        exp.exp_is_attack, exp.exp_attack_votes, exp.exp_normal_votes,
                        obs.obs_is_attack, obs.obs_attack_votes, obs.obs_normal_votes,
                        obs.obs_ipcore_cycles), UVM_LOW)
                end
            end else begin
                `uvm_warning("SCB", $sformatf("[PASS-LABEL / VOTE-DIFF] Frame %3d | TS=%0d ID=0x%03h | SW=%0b (%2d/%2d) vs DUT=%0b (%2d/%2d) | Lat=%0d cyc",
                    total_frames, obs.timestamp_us, obs.arbitration_id,
                    exp.exp_is_attack, exp.exp_attack_votes, exp.exp_normal_votes,
                    obs.obs_is_attack, obs.obs_attack_votes, obs.obs_normal_votes,
                    obs.obs_ipcore_cycles))
            end
        end else begin
            label_mismatches++;
            `uvm_error("SCB", $sformatf("[MISMATCH] Frame %3d | TS=%0d ID=0x%03h DLC=%0d | SW_Golden=%0b (%2d/%2d) != DUT=%0b (%2d/%2d)",
                total_frames, obs.timestamp_us, obs.arbitration_id, obs.raw_data_length,
                exp.exp_is_attack, exp.exp_attack_votes, exp.exp_normal_votes,
                obs.obs_is_attack, obs.obs_attack_votes, obs.obs_normal_votes))
        end
    endfunction

    virtual function void report_phase(uvm_phase phase);
        real avg_cycles = (total_frames > 0) ? (real'(total_cycles) / real'(total_frames)) : 0.0;
        real label_pct  = (total_frames > 0) ? (100.0 * real'(label_matches) / real'(total_frames)) : 0.0;
        real vote_pct   = (total_frames > 0) ? (100.0 * real'(vote_matches)  / real'(total_frames)) : 0.0;
        super.report_phase(phase);

        `uvm_info("SCB_REPORT", "============================================================", UVM_LOW)
        `uvm_info("SCB_REPORT", "         CANBUS UVM vs SW GOLDEN REFERENCE SUMMARY          ", UVM_LOW)
        `uvm_info("SCB_REPORT", "============================================================", UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Total Frames Verified : %0d", total_frames), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Label Matches (SW==HW): %0d / %0d (%.2f %%)", label_matches, total_frames, label_pct), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Exact Vote Matches    : %0d / %0d (%.2f %%)", vote_matches, total_frames, vote_pct), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("Label Mismatches      : %0d", label_mismatches), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("DUT Errors            : %0d", dut_errors), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("HW Latency (Cycles)   : min=%0d | avg=%.2f | max=%0d", min_cycles, avg_cycles, max_cycles), UVM_LOW)
        `uvm_info("SCB_REPORT", $sformatf("HW Latency (@100 MHz) : avg=%.2f ns", avg_cycles * 10.0), UVM_LOW)
        `uvm_info("SCB_REPORT", "============================================================", UVM_LOW)

        if (exp_q.size() != 0) begin
            `uvm_error("SCB_REPORT", $sformatf("Unmatched expected items left in queue: %0d", exp_q.size()))
        end else if (label_mismatches == 0 && dut_errors == 0 && total_frames > 0) begin
            `uvm_info("SCB_REPORT", ">>> VERIFICATION STATUS: ALL GOLDEN CHECKS PASSED! <<<", UVM_LOW)
        end else begin
            `uvm_error("SCB_REPORT", ">>> VERIFICATION STATUS: MISMATCH OR ERROR DETECTED! <<<")
        end
    endfunction

endclass : can_scoreboard

`endif
