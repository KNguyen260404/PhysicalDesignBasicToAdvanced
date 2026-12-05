// ============================================================================
// Sequence: can_frame_seq
// Description: Phase 2 - Drives raw CAN frames from golden_vectors.txt
// ============================================================================
`ifndef CAN_FRAME_SEQ_SV
`define CAN_FRAME_SEQ_SV

class can_frame_seq extends uvm_sequence #(can_seq_item);
    `uvm_object_utils(can_frame_seq)

    string golden_file = "../golden_ref/golden_vectors.txt";

    function new(string name = "can_frame_seq");
        super.new(name);
    endfunction

    virtual task body();
        int fd;
        int frame_idx = 0;
        string line_str;

        void'($value$plusargs("GOLDEN_FILE=%s", golden_file));
        fd = $fopen(golden_file, "r");
        if (fd == 0) begin
            `uvm_fatal("FRAME_SEQ", $sformatf("Cannot open golden file: %s", golden_file))
        end

        `uvm_info("FRAME_SEQ", "============================================================", UVM_LOW)
        `uvm_info("FRAME_SEQ", $sformatf("PHASE 2 START: Streaming CAN frames from %s", golden_file), UVM_LOW)
        `uvm_info("FRAME_SEQ", "============================================================", UVM_LOW)

        while (!$feof(fd)) begin
            if ($fgets(line_str, fd) != 0) begin
                int unsigned ts_us;
                int unsigned arb_id;
                int unsigned dlc;
                int unsigned b[8];
                int unsigned exp_atk, exp_av, exp_nv, ds_lbl;
                int parsed;

                if (line_str.len() == 0 || line_str.getc(0) == "#") begin
                    continue;
                end

                parsed = $sscanf(line_str,
                    "%d %h %d %h %h %h %h %h %h %h %h %d %d %d %d",
                    ts_us, arb_id, dlc,
                    b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7],
                    exp_atk, exp_av, exp_nv, ds_lbl);

                if (parsed == 15) begin
                    can_seq_item item = can_seq_item::type_id::create($sformatf("frame_%0d", frame_idx));
                    start_item(item);
                    item.kind             = TX_CAN_FRAME;
                    item.timestamp_us     = ts_us[31:0];
                    item.arbitration_id   = arb_id[10:0];
                    item.raw_data_length  = dlc[4:0];
                    for (int k = 0; k < 8; k++) begin
                        item.data_bytes[k] = b[k][7:0];
                    end
                    item.exp_is_attack    = exp_atk[0];
                    item.exp_attack_votes = exp_av[4:0];
                    item.exp_normal_votes = exp_nv[4:0];
                    item.dataset_label    = ds_lbl[0];
                    finish_item(item);
                    frame_idx++;

                    if ((frame_idx % 100) == 0) begin
                        `uvm_info("FRAME_SEQ", $sformatf("  Streamed %0d CAN frames...", frame_idx), UVM_LOW)
                    end
                end
            end
        end

        $fclose(fd);
        `uvm_info("FRAME_SEQ", $sformatf("PHASE 2 DONE: Streamed %0d total CAN frames.", frame_idx), UVM_LOW)
    endtask

endclass : can_frame_seq

`endif
