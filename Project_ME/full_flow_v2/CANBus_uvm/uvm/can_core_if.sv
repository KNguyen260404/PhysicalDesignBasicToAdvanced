// ============================================================================
// Interface: can_core_if
// Description: Direct handshake interface for rf_can_core_top (No AXI4)
// ============================================================================
`ifndef CAN_CORE_IF_SV
`define CAN_CORE_IF_SV
`timescale 1ns/1ps

interface can_core_if (
    input logic clk,
    input logic rst_n
);
    // Phase 1: Weight-loading interface
    logic        wt_wr_en;
    logic [4:0]  wt_tree_id;
    logic [8:0]  wt_addr;
    logic [63:0] wt_data;

    // Phase 2: Raw CAN frame inference interface
    logic        valid_in;
    logic [31:0] timestamp_us;
    logic [10:0] arbitration_id;
    logic [4:0]  raw_data_length;
    logic [7:0]  data_byte0;
    logic [7:0]  data_byte1;
    logic [7:0]  data_byte2;
    logic [7:0]  data_byte3;
    logic [7:0]  data_byte4;
    logic [7:0]  data_byte5;
    logic [7:0]  data_byte6;
    logic [7:0]  data_byte7;

    // Classifier outputs
    logic        ready;
    logic        busy;
    logic        done;
    logic        is_attack;
    logic [4:0]  attack_votes;
    logic [4:0]  normal_votes;
    logic        error;
    logic [1:0]  state_debug;
    logic        frame_accept_debug;
    logic        features_ready_debug;
    logic        rf_start_debug;

endinterface : can_core_if

`endif
