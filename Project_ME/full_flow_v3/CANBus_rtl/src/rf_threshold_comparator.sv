// ============================================================================
// Module: rf_threshold_comparator
// Description: Unsigned 32-bit threshold comparator (feature <= threshold)
// ============================================================================
`ifndef RF_THRESHOLD_COMPARATOR_SV
`define RF_THRESHOLD_COMPARATOR_SV
`timescale 1ns/1ps

module rf_threshold_comparator (
    input  logic [31:0] feature_value,
    input  logic [26:0] threshold_raw,
    output logic        go_left
);

    logic [31:0] threshold_extended;

    assign threshold_extended = {5'b0, threshold_raw};
    assign go_left            = (feature_value <= threshold_extended);

endmodule : rf_threshold_comparator

`endif
