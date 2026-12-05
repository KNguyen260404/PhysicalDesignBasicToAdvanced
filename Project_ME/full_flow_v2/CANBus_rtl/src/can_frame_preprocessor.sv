// ============================================================================
// Module: can_frame_preprocessor
// Description: 3-stage pipeline extracting 6 RF features from raw CAN frame
//              Latency: 3 clock cycles from valid_in to valid_out
// ============================================================================
`ifndef CAN_FRAME_PREPROCESSOR_SV
`define CAN_FRAME_PREPROCESSOR_SV
`timescale 1ns/1ps

module can_frame_preprocessor (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        valid_in,

    input  logic [31:0] timestamp_us,
    input  logic [10:0] arbitration_id,
    input  logic [4:0]  raw_data_length,
    input  logic [7:0]  data_byte0,
    input  logic [7:0]  data_byte1,
    input  logic [7:0]  data_byte2,
    input  logic [7:0]  data_byte3,
    input  logic [7:0]  data_byte4,
    input  logic [7:0]  data_byte5,
    input  logic [7:0]  data_byte6,
    input  logic [7:0]  data_byte7,

    output logic [10:0] arb_id_dec,
    output logic [4:0]  data_length,
    output logic [7:0]  first_byte,
    output logic [7:0]  last_byte,
    output logic [10:0] byte_sum,
    output logic [31:0] time_delta,
    output logic        valid_out
);

    logic        have_prev_timestamp;
    logic [31:0] prev_timestamp_us;

    logic [4:0]  clipped_len;
    logic [7:0]  valid_byte0, valid_byte1, valid_byte2, valid_byte3;
    logic [7:0]  valid_byte4, valid_byte5, valid_byte6, valid_byte7;
    logic [7:0]  last_byte_comb;
    logic [32:0] ts_diff_33;

    // Pipeline stage 1
    logic        s1_valid;
    logic [10:0] s1_arb_id_dec;
    logic [4:0]  s1_data_length;
    logic [7:0]  s1_first_byte;
    logic [7:0]  s1_last_byte;
    logic        s1_have_prev;
    logic [31:0] s1_cur_ts;
    logic [31:0] s1_prev_ts;
    logic [8:0]  s1_sum01, s1_sum23, s1_sum45, s1_sum67;

    // Pipeline stage 2
    logic        s2_valid;
    logic [10:0] s2_arb_id_dec;
    logic [4:0]  s2_data_length;
    logic [7:0]  s2_first_byte;
    logic [7:0]  s2_last_byte;
    logic [31:0] s2_time_delta;
    logic [9:0]  s2_sum03, s2_sum47;

    always_comb begin
        clipped_len = (raw_data_length > 5'd8) ? 5'd8 : raw_data_length;

        valid_byte0 = (clipped_len > 5'd0) ? data_byte0 : 8'd0;
        valid_byte1 = (clipped_len > 5'd1) ? data_byte1 : 8'd0;
        valid_byte2 = (clipped_len > 5'd2) ? data_byte2 : 8'd0;
        valid_byte3 = (clipped_len > 5'd3) ? data_byte3 : 8'd0;
        valid_byte4 = (clipped_len > 5'd4) ? data_byte4 : 8'd0;
        valid_byte5 = (clipped_len > 5'd5) ? data_byte5 : 8'd0;
        valid_byte6 = (clipped_len > 5'd6) ? data_byte6 : 8'd0;
        valid_byte7 = (clipped_len > 5'd7) ? data_byte7 : 8'd0;

        case (clipped_len)
            5'd0:    last_byte_comb = 8'd0;
            5'd1:    last_byte_comb = data_byte0;
            5'd2:    last_byte_comb = data_byte1;
            5'd3:    last_byte_comb = data_byte2;
            5'd4:    last_byte_comb = data_byte3;
            5'd5:    last_byte_comb = data_byte4;
            5'd6:    last_byte_comb = data_byte5;
            5'd7:    last_byte_comb = data_byte6;
            default: last_byte_comb = data_byte7;
        endcase

        // Single 33-bit subtraction in Stage 2: bit[32]=1 means s1_cur_ts < s1_prev_ts
        ts_diff_33 = {1'b0, s1_cur_ts} - {1'b0, s1_prev_ts};
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            have_prev_timestamp <= 1'b0;
            prev_timestamp_us   <= 32'd0;
            s1_valid            <= 1'b0;
            s1_arb_id_dec       <= 11'd0;
            s1_data_length      <= 5'd0;
            s1_first_byte       <= 8'd0;
            s1_last_byte        <= 8'd0;
            s1_have_prev        <= 1'b0;
            s1_cur_ts           <= 32'd0;
            s1_prev_ts          <= 32'd0;
            s1_sum01            <= 9'd0;
            s1_sum23            <= 9'd0;
            s1_sum45            <= 9'd0;
            s1_sum67            <= 9'd0;
            s2_valid            <= 1'b0;
            s2_arb_id_dec       <= 11'd0;
            s2_data_length      <= 5'd0;
            s2_first_byte       <= 8'd0;
            s2_last_byte        <= 8'd0;
            s2_time_delta       <= 32'd0;
            s2_sum03            <= 10'd0;
            s2_sum47            <= 10'd0;
            arb_id_dec          <= 11'd0;
            data_length         <= 5'd0;
            first_byte          <= 8'd0;
            last_byte           <= 8'd0;
            byte_sum            <= 11'd0;
            time_delta          <= 32'd0;
            valid_out           <= 1'b0;
        end else begin
            s1_valid  <= valid_in;
            s2_valid  <= s1_valid;
            valid_out <= s2_valid;

            if (valid_in) begin
                s1_arb_id_dec       <= arbitration_id;
                s1_data_length      <= clipped_len;
                s1_first_byte       <= (clipped_len == 5'd0) ? 8'd0 : data_byte0;
                s1_last_byte        <= last_byte_comb;
                s1_have_prev        <= have_prev_timestamp;
                s1_cur_ts           <= timestamp_us;
                s1_prev_ts          <= prev_timestamp_us;
                s1_sum01            <= {1'b0, valid_byte0} + {1'b0, valid_byte1};
                s1_sum23            <= {1'b0, valid_byte2} + {1'b0, valid_byte3};
                s1_sum45            <= {1'b0, valid_byte4} + {1'b0, valid_byte5};
                s1_sum67            <= {1'b0, valid_byte6} + {1'b0, valid_byte7};
                prev_timestamp_us   <= timestamp_us;
                have_prev_timestamp <= 1'b1;
            end

            if (s1_valid) begin
                s2_arb_id_dec  <= s1_arb_id_dec;
                s2_data_length <= s1_data_length;
                s2_first_byte  <= s1_first_byte;
                s2_last_byte   <= s1_last_byte;
                s2_time_delta  <= (!s1_have_prev || ts_diff_33[32]) ? 32'd0 : ts_diff_33[31:0];
                s2_sum03       <= {1'b0, s1_sum01} + {1'b0, s1_sum23};
                s2_sum47       <= {1'b0, s1_sum45} + {1'b0, s1_sum67};
            end

            if (s2_valid) begin
                arb_id_dec  <= s2_arb_id_dec;
                data_length <= s2_data_length;
                first_byte  <= s2_first_byte;
                last_byte   <= s2_last_byte;
                byte_sum    <= {1'b0, s2_sum03} + {1'b0, s2_sum47};
                time_delta  <= s2_time_delta;
            end
        end
    end

endmodule : can_frame_preprocessor

`endif
