// ============================================================================
// Module: rf_random_forest_classifier
// Description: 21-tree parallel Random Forest classifier with majority voting
//              and runtime tree-memory weight loading
// ============================================================================
`ifndef RF_RANDOM_FOREST_CLASSIFIER_SV
`define RF_RANDOM_FOREST_CLASSIFIER_SV
`timescale 1ns/1ps

module rf_random_forest_classifier #(
    parameter int MODEL_ID         = 0,
    parameter int NUM_TREES        = 21,
    parameter int TREE_DEPTH       = 199,
    parameter logic [31:0] CLASSIFY_TIMEOUT = 32'd4096
)(
    input  logic        clk,
    input  logic        rst_n,

    // Weight-loading port (Phase 1)
    input  logic        wt_wr_en,
    input  logic [4:0]  wt_tree_id,
    input  logic [8:0]  wt_addr,
    input  logic [63:0] wt_data,

    // Inference port (Phase 2)
    input  logic        start,
    input  logic [10:0] arb_id_dec,
    input  logic [4:0]  data_length,
    input  logic [7:0]  first_byte,
    input  logic [7:0]  last_byte,
    input  logic [10:0] byte_sum,
    input  logic [31:0] time_delta,
    output logic        done,
    output logic        is_attack,
    output logic [4:0]  attack_votes,
    output logic [4:0]  normal_votes,
    output logic        error
);

    typedef enum logic [1:0] {
        ST_IDLE     = 2'd0,
        ST_SCALE    = 2'd1,
        ST_CLASSIFY = 2'd2,
        ST_VOTE     = 2'd3
    } rf_state_e;

    rf_state_e state;
    logic        counting_active;
    logic [31:0] cycle_count;
    logic        scale_valid;
    logic        scale_done;

    logic [31:0] f0, f1, f2, f3, f4, f5;

    rf_feature_scaler u_scaler (
        .clk             (clk),
        .rst_n           (rst_n),
        .valid_in        (scale_valid),
        .arb_id_dec      (arb_id_dec),
        .data_length     (data_length),
        .first_byte      (first_byte),
        .last_byte       (last_byte),
        .byte_sum        (byte_sum),
        .time_delta      (time_delta),
        .feature_0_scaled(f0),
        .feature_1_scaled(f1),
        .feature_2_scaled(f2),
        .feature_3_scaled(f3),
        .feature_4_scaled(f4),
        .feature_5_scaled(f5),
        .valid_out       (scale_done)
    );

    logic [NUM_TREES-1:0] tree_start;
    logic [NUM_TREES-1:0] tree_done;
    logic [NUM_TREES-1:0] tree_vote_attack;
    logic [NUM_TREES-1:0] tree_error;
    logic [NUM_TREES-1:0] latched_tree_votes;
    logic [NUM_TREES-1:0] latched_tree_errors;
    logic [NUM_TREES-1:0] latched_tree_done;
    logic [4:0]           latched_attack_count;

    genvar i;
    generate
        for (i = 0; i < NUM_TREES; i++) begin : gen_tree_array
            logic tree_wt_wr_en;
            assign tree_wt_wr_en = wt_wr_en && (wt_tree_id == i[4:0]);

            rf_single_tree #(
                .MODEL_ID  (MODEL_ID),
                .TREE_INDEX(i),
                .TREE_DEPTH(TREE_DEPTH)
            ) u_tree (
                .clk             (clk),
                .rst_n           (rst_n),
                .wt_wr_en        (tree_wt_wr_en),
                .wt_addr         (wt_addr),
                .wt_data         (wt_data),
                .start           (tree_start[i]),
                .feature_0_scaled(f0),
                .feature_1_scaled(f1),
                .feature_2_scaled(f2),
                .feature_3_scaled(f3),
                .feature_4_scaled(f4),
                .feature_5_scaled(f5),
                .done            (tree_done[i]),
                .vote_attack     (tree_vote_attack[i]),
                .error           (tree_error[i])
            );
        end
    endgenerate

    logic [4:0]           attack_count;
    logic [NUM_TREES-1:0] accumulated_tree_done;
    logic [NUM_TREES-1:0] accumulated_tree_votes;
    logic [NUM_TREES-1:0] accumulated_tree_errors;
    logic                 all_trees_done;

    assign accumulated_tree_done   = latched_tree_done   | tree_done;
    assign accumulated_tree_votes  = latched_tree_votes  | (tree_vote_attack & tree_done);
    assign accumulated_tree_errors = latched_tree_errors | (tree_error       & tree_done);
    assign all_trees_done          = &accumulated_tree_done;

    always_comb begin
        attack_count = 5'd0;
        for (int j = 0; j < NUM_TREES; j++) begin
            if (accumulated_tree_votes[j]) begin
                attack_count = attack_count + 5'd1;
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state                <= ST_IDLE;
            done                 <= 1'b0;
            is_attack            <= 1'b0;
            attack_votes         <= 5'd0;
            normal_votes         <= 5'd0;
            error                <= 1'b0;
            scale_valid          <= 1'b0;
            tree_start           <= '0;
            cycle_count          <= 32'd0;
            counting_active      <= 1'b0;
            latched_tree_votes   <= '0;
            latched_tree_errors  <= '0;
            latched_tree_done    <= '0;
            latched_attack_count <= 5'd0;
        end else begin
            scale_valid <= 1'b0;
            tree_start  <= '0;

            if (counting_active) begin
                cycle_count <= cycle_count + 32'd1;
            end

            case (state)
                ST_IDLE: begin
                    done  <= 1'b0;
                    error <= 1'b0;
                    if (start) begin
                        scale_valid          <= 1'b1;
                        state                <= ST_SCALE;
                        cycle_count          <= 32'd0;
                        counting_active      <= 1'b1;
                        latched_tree_votes   <= '0;
                        latched_tree_errors  <= '0;
                        latched_tree_done    <= '0;
                        latched_attack_count <= 5'd0;
                    end
                end

                ST_SCALE: begin
                    if (scale_done) begin
                        tree_start <= {NUM_TREES{1'b1}};
                        state      <= ST_CLASSIFY;
                    end
                end

                ST_CLASSIFY: begin
                    latched_tree_votes  <= accumulated_tree_votes;
                    latched_tree_errors <= accumulated_tree_errors;
                    latched_tree_done   <= accumulated_tree_done;

                    if (all_trees_done) begin
                        latched_attack_count <= attack_count;
                        state                <= ST_VOTE;
                    end else if (cycle_count >= CLASSIFY_TIMEOUT) begin
                        latched_tree_done    <= {NUM_TREES{1'b1}};
                        latched_tree_errors  <= accumulated_tree_errors | ~accumulated_tree_done;
                        latched_attack_count <= attack_count;
                        state                <= ST_VOTE;
                    end
                end

                ST_VOTE: begin
                    attack_votes    <= latched_attack_count;
                    normal_votes    <= NUM_TREES[4:0] - latched_attack_count;
                    is_attack       <= (latched_attack_count > (NUM_TREES / 2));
                    error           <= |latched_tree_errors;
                    done            <= 1'b1;
                    counting_active <= 1'b0;
                    state           <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule : rf_random_forest_classifier

`endif
