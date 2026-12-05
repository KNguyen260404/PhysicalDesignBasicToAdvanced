// ============================================================================
// Class: can_seq_item
// Description: UVM sequence item for both Weight-Load and CAN-Frame packets
// ============================================================================
`ifndef CAN_SEQ_ITEM_SV
`define CAN_SEQ_ITEM_SV

typedef enum logic {
    TX_WEIGHT_LOAD = 1'b1,
    TX_CAN_FRAME   = 1'b0
} can_tx_kind_e;

class can_seq_item extends uvm_sequence_item;
    `uvm_object_utils(can_seq_item)

    // Transaction type
    rand can_tx_kind_e kind;

    // Phase 1: Weight-load fields
    rand bit [4:0]  wt_tree_id;
    rand bit [8:0]  wt_addr;
    rand bit [63:0] wt_data;

    // Phase 2: Raw CAN frame fields
    rand bit [31:0] timestamp_us;
    rand bit [10:0] arbitration_id;
    rand bit [4:0]  raw_data_length;
    rand bit [7:0]  data_bytes[8];

    // Software Golden Reference expectations (from golden_vectors.txt)
    bit             exp_is_attack;
    bit [4:0]       exp_attack_votes;
    bit [4:0]       exp_normal_votes;
    bit             dataset_label;

    // DUT Observed response fields
    bit             obs_is_attack;
    bit [4:0]       obs_attack_votes;
    bit [4:0]       obs_normal_votes;
    bit             obs_error;
    bit [9:0]       obs_ipcore_cycles;

    function new(string name = "can_seq_item");
        super.new(name);
    endfunction

    virtual function void do_copy(uvm_object rhs);
        can_seq_item rhs_item;
        super.do_copy(rhs);
        if (!$cast(rhs_item, rhs)) begin
            `uvm_fatal("SEQ_ITEM", "do_copy cast failed")
        end
        this.kind              = rhs_item.kind;
        this.wt_tree_id        = rhs_item.wt_tree_id;
        this.wt_addr           = rhs_item.wt_addr;
        this.wt_data           = rhs_item.wt_data;
        this.timestamp_us      = rhs_item.timestamp_us;
        this.arbitration_id    = rhs_item.arbitration_id;
        this.raw_data_length   = rhs_item.raw_data_length;
        for (int i = 0; i < 8; i++) begin
            this.data_bytes[i] = rhs_item.data_bytes[i];
        end
        this.exp_is_attack     = rhs_item.exp_is_attack;
        this.exp_attack_votes  = rhs_item.exp_attack_votes;
        this.exp_normal_votes  = rhs_item.exp_normal_votes;
        this.dataset_label     = rhs_item.dataset_label;
        this.obs_is_attack     = rhs_item.obs_is_attack;
        this.obs_attack_votes  = rhs_item.obs_attack_votes;
        this.obs_normal_votes  = rhs_item.obs_normal_votes;
        this.obs_error         = rhs_item.obs_error;
        this.obs_ipcore_cycles = rhs_item.obs_ipcore_cycles;
    endfunction

    function logic [127:0] pack_tdata();
        logic [127:0] tdata;
        tdata = 128'd0;
        if (kind == TX_WEIGHT_LOAD) begin
            tdata[63:0]  = wt_data;
            tdata[72:64] = wt_addr;
            tdata[77:73] = wt_tree_id;
        end else begin
            tdata[31:0]   = timestamp_us;
            tdata[42:32]  = arbitration_id;
            tdata[47:43]  = raw_data_length;
            tdata[55:48]  = data_bytes[0];
            tdata[63:56]  = data_bytes[1];
            tdata[71:64]  = data_bytes[2];
            tdata[79:72]  = data_bytes[3];
            tdata[87:80]  = data_bytes[4];
            tdata[95:88]  = data_bytes[5];
            tdata[103:96] = data_bytes[6];
            tdata[111:104]= data_bytes[7];
        end
        return tdata;
    endfunction

    function string convert2string();
        if (kind == TX_WEIGHT_LOAD) begin
            return $sformatf("WEIGHT_LOAD tree=%0d addr=%0d data=0x%016h",
                             wt_tree_id, wt_addr, wt_data);
        end else begin
            return $sformatf("CAN_FRAME ts=%0d id=0x%03h dlc=%0d exp_atk=%0b (votes %0d/%0d) obs_atk=%0b (votes %0d/%0d) cyc=%0d",
                             timestamp_us, arbitration_id, raw_data_length,
                             exp_is_attack, exp_attack_votes, exp_normal_votes,
                             obs_is_attack, obs_attack_votes, obs_normal_votes,
                             obs_ipcore_cycles);
        end
    endfunction

endclass : can_seq_item

`endif
