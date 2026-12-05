// ============================================================================
// Module: rf_feature_selector
// Description: Combinational 6-to-1 feature multiplexer
// ============================================================================
`ifndef RF_FEATURE_SELECTOR_SV
`define RF_FEATURE_SELECTOR_SV
`timescale 1ns/1ps

module rf_feature_selector (
    input  logic [2:0]  feature_id,
    input  logic [31:0] feature_0_scaled,
    input  logic [31:0] feature_1_scaled,
    input  logic [31:0] feature_2_scaled,
    input  logic [31:0] feature_3_scaled,
    input  logic [31:0] feature_4_scaled,
    input  logic [31:0] feature_5_scaled,
    output logic [31:0] selected_feature,
    output logic        error
);

    always_comb begin
        error            = 1'b0;
        selected_feature = 32'd0;
        case (feature_id)
            3'd0:    selected_feature = feature_0_scaled;
            3'd1:    selected_feature = feature_1_scaled;
            3'd2:    selected_feature = feature_2_scaled;
            3'd3:    selected_feature = feature_3_scaled;
            3'd4:    selected_feature = feature_4_scaled;
            3'd5:    selected_feature = feature_5_scaled;
            default: error            = 1'b1;
        endcase
    end

endmodule : rf_feature_selector

`endif
