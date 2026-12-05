// ============================================================================
// Package: rf_can_pkg
// Description: Shared parameters and types for CAN Bus Random Forest IP Core
// ============================================================================
`ifndef RF_CAN_PKG_SV
`define RF_CAN_PKG_SV
`timescale 1ns/1ps

package rf_can_pkg;

    localparam int NUM_TREES        = 21;
    localparam int TREE_DEPTH       = 199;
    localparam int MAX_TREE_DEPTH   = 50;
    localparam int NODE_WIDTH       = 64;
    localparam int ADDR_WIDTH       = 9;
    localparam int TREE_ID_WIDTH    = 5;
    localparam int AXIS_DATA_WIDTH  = 128;
    localparam int AXIS_KEEP_WIDTH  = 16;
    localparam logic [31:0] CLASSIFY_TIMEOUT = 32'd4096;

    // 64-bit Decision Tree Node Layout:
    // [63:56] node_id     (8-bit)
    // [55:53] feature_idx (3-bit)
    // [52:26] threshold   (27-bit unsigned fixed-point)
    // [25:18] right_child (8-bit)
    // [17:10] left_child  (8-bit)
    // [9:2]   node_type   (8-bit: 0x01 = Attack leaf, 0x00 = Normal leaf/internal)
    // [1:0]   reserved    (2-bit)
    typedef struct packed {
        logic [7:0]  node_id;
        logic [2:0]  feature_idx;
        logic [26:0] threshold;
        logic [7:0]  right_child;
        logic [7:0]  left_child;
        logic [7:0]  node_type;
        logic [1:0]  reserved;
    } rf_node_t;

endpackage : rf_can_pkg

`endif
