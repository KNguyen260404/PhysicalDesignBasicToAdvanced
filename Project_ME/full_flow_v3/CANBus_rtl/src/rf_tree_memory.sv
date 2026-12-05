// ============================================================================
// Module: rf_tree_memory
// Description: Writable 64-bit x 199 node memory for a single decision tree.
//              Supports runtime weight loading (Phase 1) and inference read (Phase 2).
// ============================================================================
`ifndef RF_TREE_MEMORY_SV
`define RF_TREE_MEMORY_SV
`timescale 1ns/1ps

module rf_tree_memory #(
    parameter int MODEL_ID   = 0,
    parameter int TREE_INDEX = 0,
    parameter int TREE_DEPTH = 199
)(
    input  logic        clk,
    input  logic        rst_n,

    // Weight-loading write port
    input  logic        wr_en,
    input  logic [8:0]  wr_addr,
    input  logic [63:0] wr_data,

    // Inference read port
    input  logic        read_enable,
    input  logic [8:0]  node_addr,
    output logic [63:0] node_data,
    output logic        data_valid
);

    (* ram_style = "block" *) logic [63:0] tree_mem [0:TREE_DEPTH-1];

`ifdef SIM_PRELOAD_MEM
    initial begin
        case (TREE_INDEX)
             0: $readmemb("mem/tree_0.mem",  tree_mem);
             1: $readmemb("mem/tree_1.mem",  tree_mem);
             2: $readmemb("mem/tree_2.mem",  tree_mem);
             3: $readmemb("mem/tree_3.mem",  tree_mem);
             4: $readmemb("mem/tree_4.mem",  tree_mem);
             5: $readmemb("mem/tree_5.mem",  tree_mem);
             6: $readmemb("mem/tree_6.mem",  tree_mem);
             7: $readmemb("mem/tree_7.mem",  tree_mem);
             8: $readmemb("mem/tree_8.mem",  tree_mem);
             9: $readmemb("mem/tree_9.mem",  tree_mem);
            10: $readmemb("mem/tree_10.mem", tree_mem);
            11: $readmemb("mem/tree_11.mem", tree_mem);
            12: $readmemb("mem/tree_12.mem", tree_mem);
            13: $readmemb("mem/tree_13.mem", tree_mem);
            14: $readmemb("mem/tree_14.mem", tree_mem);
            15: $readmemb("mem/tree_15.mem", tree_mem);
            16: $readmemb("mem/tree_16.mem", tree_mem);
            17: $readmemb("mem/tree_17.mem", tree_mem);
            18: $readmemb("mem/tree_18.mem", tree_mem);
            19: $readmemb("mem/tree_19.mem", tree_mem);
            20: $readmemb("mem/tree_20.mem", tree_mem);
            default: $readmemb("mem/tree_0.mem", tree_mem);
        endcase
    end
`endif

    // Synchronous weight write
    always_ff @(posedge clk) begin
        if (wr_en && (wr_addr < TREE_DEPTH[8:0])) begin
            tree_mem[wr_addr] <= wr_data;
        end
    end

    // Combinational read for single-cycle node traversal
    always_comb begin
        if (read_enable && (node_addr < TREE_DEPTH[8:0])) begin
            node_data  = tree_mem[node_addr];
            data_valid = 1'b1;
        end else begin
            node_data  = 64'd0;
            data_valid = 1'b0;
        end
    end

endmodule : rf_tree_memory

`endif
