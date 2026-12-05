// ============================================================================
// Sequence: can_weight_load_seq
// Description: Phase 1 - Loads all 21 tree_*.mem weights into DUT memory
// ============================================================================
`ifndef CAN_WEIGHT_LOAD_SEQ_SV
`define CAN_WEIGHT_LOAD_SEQ_SV

class can_weight_load_seq extends uvm_sequence #(can_seq_item);
    `uvm_object_utils(can_weight_load_seq)

    string mem_dir = "../../CANBus_rtl/src/mem";

    function new(string name = "can_weight_load_seq");
        super.new(name);
    endfunction

    virtual task body();
        int total_nodes = 0;
        void'($value$plusargs("MEM_DIR=%s", mem_dir));

        `uvm_info("WT_SEQ", "============================================================", UVM_LOW)
        `uvm_info("WT_SEQ", $sformatf("PHASE 1 START: Loading 21 tree memories from %s", mem_dir), UVM_LOW)
        `uvm_info("WT_SEQ", "============================================================", UVM_LOW)

        for (int t = 0; t < 21; t++) begin
            string fname;
            int fd;
            int addr;
            string line_str;
            logic [63:0] node_bits;

            fname = $sformatf("%s/tree_%0d.mem", mem_dir, t);
            fd = $fopen(fname, "r");
            if (fd == 0) begin
                `uvm_fatal("WT_SEQ", $sformatf("Cannot open memory file: %s", fname))
            end

            addr = 0;
            while (!$feof(fd) && addr < 199) begin
                if ($fgets(line_str, fd) != 0) begin
                    if ($sscanf(line_str, "%b", node_bits) == 1) begin
                        can_seq_item item = can_seq_item::type_id::create($sformatf("wt_t%0d_n%0d", t, addr));
                        start_item(item);
                        item.kind       = TX_WEIGHT_LOAD;
                        item.wt_tree_id = t[4:0];
                        item.wt_addr    = addr[8:0];
                        item.wt_data    = node_bits;
                        finish_item(item);
                        addr++;
                        total_nodes++;
                    end
                end
            end
            $fclose(fd);
            `uvm_info("WT_SEQ", $sformatf("  [Tree %2d/20] Loaded %3d nodes from %s", t, addr, fname), UVM_LOW)
        end

        `uvm_info("WT_SEQ", $sformatf("PHASE 1 DONE: Successfully loaded %0d total nodes into 21 trees.", total_nodes), UVM_LOW)
    endtask

endclass : can_weight_load_seq

`endif
