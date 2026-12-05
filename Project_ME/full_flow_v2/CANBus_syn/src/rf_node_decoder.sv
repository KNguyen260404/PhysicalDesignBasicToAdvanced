// ============================================================================
// Module: rf_node_decoder
// Description: Unpacks 64-bit decision tree node word into fields
// ============================================================================
`ifndef RF_NODE_DECODER_SV
`define RF_NODE_DECODER_SV
`timescale 1ns/1ps

module rf_node_decoder (
    input  logic [63:0] node_data,
    output logic [7:0]  node_id,
    output logic [2:0]  feature_idx,
    output logic [26:0] threshold,
    output logic [7:0]  right_child,
    output logic [7:0]  left_child,
    output logic [7:0]  node_type,
    output logic        is_leaf
);

    assign node_id     = node_data[63:56];
    assign feature_idx = node_data[55:53];
    assign threshold   = node_data[52:26];
    assign right_child = node_data[25:18];
    assign left_child  = node_data[17:10];
    assign node_type   = node_data[9:2];

    assign is_leaf     = (node_type == 8'h01) ||
                         ((left_child == 8'h00) && (right_child == 8'h00));

endmodule : rf_node_decoder

`endif
