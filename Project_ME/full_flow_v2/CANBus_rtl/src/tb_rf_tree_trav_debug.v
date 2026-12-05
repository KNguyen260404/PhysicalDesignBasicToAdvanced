`timescale 1ns/1ps

module tb_rf_tree_trav_debug;
    reg         clk;
    reg         rst_n;
    reg         start;
    reg [10:0]  arb_id_dec;
    reg [4:0]   data_length;
    reg [7:0]   first_byte;
    reg [7:0]   last_byte;
    reg [10:0]  byte_sum;
    reg [31:0]  time_delta;

    wire        done;
    wire        is_attack;
    wire [4:0]  attack_votes;
    wire [4:0]  normal_votes;
    wire        error;

    integer sim_cycle;
    integer rf_start_cycle;
    integer done_cycle;

    rf_random_forest_classifier dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .arb_id_dec(arb_id_dec),
        .data_length(data_length),
        .first_byte(first_byte),
        .last_byte(last_byte),
        .byte_sum(byte_sum),
        .time_delta(time_delta),
        .done(done),
        .is_attack(is_attack),
        .attack_votes(attack_votes),
        .normal_votes(normal_votes),
        .error(error)
    );

    function [8*10-1:0] tree_state_name;
        input [2:0] state;
        begin
            case (state)
                3'd0: tree_state_name = "IDLE";
                3'd1: tree_state_name = "DECODE";
                3'd2: tree_state_name = "DONE";
                default: tree_state_name = "UNKNOWN";
            endcase
        end
    endfunction

    function [8*10-1:0] rf_state_name;
        input [2:0] state;
        begin
            case (state)
                3'd0: rf_state_name = "IDLE";
                3'd1: rf_state_name = "SCALE";
                3'd2: rf_state_name = "CLASSIFY";
                3'd3: rf_state_name = "VOTE";
                default: rf_state_name = "UNKNOWN";
            endcase
        end
    endfunction

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    always @(posedge clk) begin
        sim_cycle <= sim_cycle + 1;
    end

    task run_case;
        input [8*24-1:0] case_name;
        input [10:0] case_arb_id_dec;
        input [4:0]  case_data_length;
        input [7:0]  case_first_byte;
        input [7:0]  case_last_byte;
        input [10:0] case_byte_sum;
        input [31:0] case_time_delta;
        input integer watch_tree_idx;
        integer cycles_waited;
        integer prev_depth;
        integer level_start_cycle;
        integer level_cycles;
        begin
            while (dut.state != 2'd0) @(posedge clk);

            arb_id_dec  = case_arb_id_dec;
            data_length = case_data_length;
            first_byte  = case_first_byte;
            last_byte   = case_last_byte;
            byte_sum    = case_byte_sum;
            time_delta  = case_time_delta;
            start       = 1'b1;

            rf_start_cycle = -1;
            done_cycle = -1;
            cycles_waited = 0;
            prev_depth = -1;
            level_start_cycle = -1;

            $display("");
            $display("============================================================");
            $display("CASE=%0s WATCH_TREE=t%0d", case_name, watch_tree_idx);
            $display("Features: arb=%0d len=%0d first=%0d last=%0d sum=%0d delta=%0d",
                     case_arb_id_dec, case_data_length, case_first_byte,
                     case_last_byte, case_byte_sum, case_time_delta);
            $display("============================================================");

            @(posedge clk);
            start = 1'b0;

            while (!done && cycles_waited < 500) begin
                if (rf_start_cycle < 0 && dut.tree_start != 21'd0)
                    rf_start_cycle = sim_cycle;

                if (watch_tree_idx == 1) begin
                    if (dut.tree_array[1].tree.depth_counter !== prev_depth) begin
                        if (prev_depth >= 0) begin
                            level_cycles = sim_cycle - level_start_cycle;
                            $display("  depth %0d consumed %0d cycles", prev_depth, level_cycles);
                        end
                        prev_depth = dut.tree_array[1].tree.depth_counter;
                        level_start_cycle = sim_cycle;
                    end
                    $display("cy=%0d rf=%0s tree=%0s addr=%0d depth=%0d mem_valid=%0b leaf=%0b done=%0b",
                             sim_cycle,
                             rf_state_name(dut.state),
                             tree_state_name(dut.tree_array[1].tree.state),
                             dut.tree_array[1].tree.current_node_addr,
                             dut.tree_array[1].tree.depth_counter,
                             dut.tree_array[1].tree.mem_valid,
                             dut.tree_array[1].tree.is_leaf,
                             dut.tree_array[1].tree.done);
                end else if (watch_tree_idx == 14) begin
                    if (dut.tree_array[14].tree.depth_counter !== prev_depth) begin
                        if (prev_depth >= 0) begin
                            level_cycles = sim_cycle - level_start_cycle;
                            $display("  depth %0d consumed %0d cycles", prev_depth, level_cycles);
                        end
                        prev_depth = dut.tree_array[14].tree.depth_counter;
                        level_start_cycle = sim_cycle;
                    end
                    $display("cy=%0d rf=%0s tree=%0s addr=%0d depth=%0d mem_valid=%0b leaf=%0b done=%0b",
                             sim_cycle,
                             rf_state_name(dut.state),
                             tree_state_name(dut.tree_array[14].tree.state),
                             dut.tree_array[14].tree.current_node_addr,
                             dut.tree_array[14].tree.depth_counter,
                             dut.tree_array[14].tree.mem_valid,
                             dut.tree_array[14].tree.is_leaf,
                             dut.tree_array[14].tree.done);
                end

                @(posedge clk);
                cycles_waited = cycles_waited + 1;
            end

            done_cycle = sim_cycle;
            if (prev_depth >= 0 && level_start_cycle >= 0) begin
                level_cycles = sim_cycle - level_start_cycle;
                $display("  depth %0d consumed %0d cycles", prev_depth, level_cycles);
            end

            $display("RF done at cycle %0d, tree_start at cycle %0d, ipcore span=%0d",
                     done_cycle, rf_start_cycle, done_cycle - rf_start_cycle);
            $display("Votes attack=%0d normal=%0d err=%0b", attack_votes, normal_votes, error);
            repeat (4) @(posedge clk);
        end
    endtask

    initial begin
        rst_n = 1'b0;
        start = 1'b0;
        arb_id_dec = 11'd0;
        data_length = 5'd0;
        first_byte = 8'd0;
        last_byte = 8'd0;
        byte_sum = 11'd0;
        time_delta = 32'd0;
        sim_cycle = 0;

        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        // Attack-like sample from generated testbench, slowest tree t1 with 44 traversal cycles.
        run_case("attack_t1", 11'd0, 5'd8, 8'd0, 8'd0, 11'd0, 32'd269414311, 1);

        // Sample matching the longest traversal observed in generated testbench, slowest tree t14.
        run_case("normal_t14", 11'd880, 5'd8, 8'd0, 8'd0, 11'd32, 32'd0, 14);

        $finish;
    end
endmodule
