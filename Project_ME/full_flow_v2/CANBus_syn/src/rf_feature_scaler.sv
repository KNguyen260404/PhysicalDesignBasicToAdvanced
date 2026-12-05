// ============================================================================
// Module: rf_feature_scaler
// Description: Scales 6 CAN bus features into 32-bit fixed-point Q-formats
// ============================================================================
`ifndef RF_FEATURE_SCALER_SV
`define RF_FEATURE_SCALER_SV
`timescale 1ns/1ps

module rf_feature_scaler (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        valid_in,
    input  logic [10:0] arb_id_dec,
    input  logic [4:0]  data_length,
    input  logic [7:0]  first_byte,
    input  logic [7:0]  last_byte,
    input  logic [10:0] byte_sum,
    input  logic [31:0] time_delta,
    output logic [31:0] feature_0_scaled,
    output logic [31:0] feature_1_scaled,
    output logic [31:0] feature_2_scaled,
    output logic [31:0] feature_3_scaled,
    output logic [31:0] feature_4_scaled,
    output logic [31:0] feature_5_scaled,
    output logic        valid_out
);

    logic [31:0] f0_comb, f1_comb, f2_comb, f3_comb, f4_comb, f5_comb;

    always_comb begin
        f0_comb = {21'b0, arb_id_dec}  << 16; // Q11.16
        f1_comb = {27'b0, data_length} << 23; // Q4.23
        f2_comb = {24'b0, first_byte}  << 19; // Q8.19
        f3_comb = {24'b0, last_byte}   << 19; // Q8.19
        f4_comb = {21'b0, byte_sum}    << 16; // Q11.16
        f5_comb = time_delta * 32'd134;       // us -> Q0.27 approx
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            feature_0_scaled <= 32'd0;
            feature_1_scaled <= 32'd0;
            feature_2_scaled <= 32'd0;
            feature_3_scaled <= 32'd0;
            feature_4_scaled <= 32'd0;
            feature_5_scaled <= 32'd0;
            valid_out        <= 1'b0;
        end else if (valid_in) begin
            feature_0_scaled <= f0_comb;
            feature_1_scaled <= f1_comb;
            feature_2_scaled <= f2_comb;
            feature_3_scaled <= f3_comb;
            feature_4_scaled <= f4_comb;
            feature_5_scaled <= f5_comb;
            valid_out        <= 1'b1;
        end else begin
            valid_out        <= 1'b0;
        end
    end

endmodule : rf_feature_scaler

`endif
