// ============================================================================
// Module: rf_can_core_top
// Description: Top core connecting CAN frame preprocessor with Random Forest
//              classifier and exposing runtime tree-memory weight loading
// ============================================================================
`ifndef RF_CAN_CORE_TOP_SV
`define RF_CAN_CORE_TOP_SV
`timescale 1ns/1ps

module rf_can_core_top #(
    parameter int MODEL_ID = 0
)(
    input  logic        clk,
    input  logic        rst_n,

    // Weight-loading interface (Phase 1)
    input  logic        wt_wr_en,
    input  logic [4:0]  wt_tree_id,
    input  logic [8:0]  wt_addr,
    input  logic [63:0] wt_data,

    // CAN frame inference interface (Phase 2)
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

    output logic        ready,
    output logic        busy,
    output logic        done,
    output logic        is_attack,
    output logic [4:0]  attack_votes,
    output logic [4:0]  normal_votes,
    output logic        error,
    output logic [1:0]  state_debug,
    output logic        frame_accept_debug,
    output logic        features_ready_debug,
    output logic        rf_start_debug
);

    typedef enum logic [1:0] {
        ST_IDLE    = 2'd0,
        ST_PREPROC = 2'd1,
        ST_RF      = 2'd2
    } top_state_e;

    top_state_e state;
    logic       rf_start;

    logic        frame_accept;
    logic [10:0] arb_id_dec;
    logic [4:0]  data_length;
    logic [7:0]  first_byte;
    logic [7:0]  last_byte;
    logic [10:0] byte_sum;
    logic [31:0] time_delta;
    logic        features_ready;

    assign ready                = (state == ST_IDLE);
    assign busy                 = !ready;
    assign frame_accept         = valid_in && ready;
    assign state_debug          = state;
    assign frame_accept_debug   = frame_accept;
    assign features_ready_debug = features_ready;
    assign rf_start_debug       = rf_start;

    can_frame_preprocessor u_preprocess (
        .clk            (clk),
        .rst_n          (rst_n),
        .valid_in       (frame_accept),
        .timestamp_us   (timestamp_us),
        .arbitration_id (arbitration_id),
        .raw_data_length(raw_data_length),
        .data_byte0     (data_byte0),
        .data_byte1     (data_byte1),
        .data_byte2     (data_byte2),
        .data_byte3     (data_byte3),
        .data_byte4     (data_byte4),
        .data_byte5     (data_byte5),
        .data_byte6     (data_byte6),
        .data_byte7     (data_byte7),
        .arb_id_dec     (arb_id_dec),
        .data_length    (data_length),
        .first_byte     (first_byte),
        .last_byte      (last_byte),
        .byte_sum       (byte_sum),
        .time_delta     (time_delta),
        .valid_out      (features_ready)
    );

    rf_random_forest_classifier #(
        .MODEL_ID(MODEL_ID)
    ) u_rf (
        .clk         (clk),
        .rst_n       (rst_n),
        .wt_wr_en    (wt_wr_en && ready),
        .wt_tree_id  (wt_tree_id),
        .wt_addr     (wt_addr),
        .wt_data     (wt_data),
        .start       (rf_start),
        .arb_id_dec  (arb_id_dec),
        .data_length (data_length),
        .first_byte  (first_byte),
        .last_byte   (last_byte),
        .byte_sum    (byte_sum),
        .time_delta  (time_delta),
        .done        (done),
        .is_attack   (is_attack),
        .attack_votes(attack_votes),
        .normal_votes(normal_votes),
        .error       (error)
    );

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= ST_IDLE;
            rf_start <= 1'b0;
        end else begin
            rf_start <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (frame_accept) begin
                        state <= ST_PREPROC;
                    end
                end

                ST_PREPROC: begin
                    if (features_ready) begin
                        rf_start <= 1'b1;
                        state    <= ST_RF;
                    end
                end

                ST_RF: begin
                    if (done) begin
                        state <= ST_IDLE;
                    end
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule : rf_can_core_top

`endif
