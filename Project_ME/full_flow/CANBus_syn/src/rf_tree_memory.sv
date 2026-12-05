// ============================================================================
// Module: rf_tree_memory
// Description: 199 x 64-bit synchronous-read/write decision tree memory.
//              - With `define USE_SRAM_MACRO (Genus/Innovus): instantiates
//                2 x MEM1_256X32 single-port SRAM macros (256x64).
//              - Without `define USE_SRAM_MACRO (RTL/UVM sim): behavioral
//                1-cycle synchronous-read RAM matching MEM1_256X32 timing.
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

    // Weight-loading write port (Phase 1)
    input  logic        wr_en,
    input  logic [8:0]  wr_addr,
    input  logic [63:0] wr_data,

    // Inference read port (Phase 2 - 1-cycle synchronous read)
    input  logic        read_enable,
    input  logic [8:0]  node_addr,
    output logic [63:0] node_data,
    output logic        data_valid
);

    logic        mem_ce;
    logic        mem_we;
    logic [7:0]  mem_addr;
    logic [63:0] mem_q;
    logic        read_valid_q;

    assign mem_ce   = wr_en | read_enable;
    assign mem_we   = wr_en;
    assign mem_addr = wr_en ? wr_addr[7:0] : node_addr[7:0];

`ifdef USE_SRAM_MACRO
    // 2 x MEM1_256X32 = 256 x 64-bit synchronous single-port SRAM
    MEM1_256X32 u_sram_lo (
        .CK (clk),
        .CE (mem_ce),
        .WE (mem_we),
        .A  (mem_addr),
        .D  (wr_data[31:0]),
        .Q  (mem_q[31:0])
    );

    MEM1_256X32 u_sram_hi (
        .CK (clk),
        .CE (mem_ce),
        .WE (mem_we),
        .A  (mem_addr),
        .D  (wr_data[63:32]),
        .Q  (mem_q[63:32])
    );
`else
    // Behavioral 1-cycle synchronous-read RAM (matches MEM1_256X32 timing)
    logic [63:0] tree_mem [0:255];

    always_ff @(posedge clk) begin
        if (mem_ce) begin
            if (mem_we) begin
                tree_mem[mem_addr] <= wr_data;
            end else begin
                mem_q <= tree_mem[mem_addr];
            end
        end
    end
`endif

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            read_valid_q <= 1'b0;
        end else begin
            read_valid_q <= read_enable && !wr_en && (node_addr < TREE_DEPTH[8:0]);
        end
    end

    assign node_data  = mem_q;
    assign data_valid = read_valid_q;

endmodule : rf_tree_memory

`endif
