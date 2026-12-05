`timescale 1ns/1ps

module tb_rf_can_axis_slave_generated;
    reg         clk;
    reg         rst_n;
    reg [127:0] s_axis_tdata;
    reg [15:0]  s_axis_tkeep;
    reg         s_axis_tvalid;
    reg         s_axis_tlast;

    wire        s_axis_tready;
    wire        result_valid;
    wire        is_attack;
    wire [4:0]  attack_votes;
    wire [4:0]  normal_votes;
    wire        error;
    wire        core_busy;
    wire [9:0]  preprocess_cycles_hw;
    wire [9:0]  ipcore_cycles_hw;
    wire [9:0]  e2e_cycles_hw;
    wire        latency_valid_hw;
    wire        latency_overflow_hw;

    integer fd;
    integer line_num;
    integer parsed;
    integer data_len_i;
    integer arb_id_i;
    integer b0_i, b1_i, b2_i, b3_i, b4_i, b5_i, b6_i, b7_i;
    integer timestamp_us_i;
    integer expected_attack;
    integer cycles_waited;
    integer test_count;
    integer fgets_status;
    integer sim_cycle;
    integer handshake_cycle;
    integer pre_start_cycle;
    integer preprocess_done_cycle;
    integer rf_start_cycle;
    integer core_done_cycle;
    integer result_valid_cycle;
    integer e2e_cycles;
    integer preprocess_cycles;
    integer ipcore_cycles;
    integer scale_done_cycle;
    integer tree_start_issue_cycle;
    integer classify_enter_cycle;
    integer vote_enter_cycle;
    integer scale_phase_cycles;
    integer launch_gap_cycles;
    integer traversal_cycles;
    integer vote_tail_cycles;
    integer slowest_tree_idx;
    integer slowest_tree_cycles;
    integer ti;

    integer tree_done_cycle [0:20];

    reg [8*256-1:0] line_buf;
    reg [8*8-1:0]   label_text;
    reg [8*256-1:0] input_file;
    reg [8*256-1:0] fallback_file_0;
    reg [8*256-1:0] fallback_file_1;
    reg [8*256-1:0] fallback_file_2;
    real ts_sec;
    real base_ts_sec;
    reg  have_base_ts;
    reg  hw_label;

    rf_can_axis_slave #(
        .MODEL_ID(0),
        .C_S_AXIS_TDATA_WIDTH(128)
    ) dut (
        .s_axis_aclk(clk),
        .s_axis_aresetn(rst_n),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tkeep(s_axis_tkeep),
        .s_axis_tvalid(s_axis_tvalid),
        .s_axis_tready(s_axis_tready),
        .s_axis_tlast(s_axis_tlast),
        .result_valid(result_valid),
        .is_attack(is_attack),
        .attack_votes(attack_votes),
        .normal_votes(normal_votes),
        .error(error),
        .core_busy(core_busy),
        .preprocess_cycles(preprocess_cycles_hw),
        .ipcore_cycles(ipcore_cycles_hw),
        .e2e_cycles(e2e_cycles_hw),
        .latency_valid(latency_valid_hw),
        .latency_overflow(latency_overflow_hw)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n         = 1'b0;
        s_axis_tdata  = 128'd0;
        s_axis_tkeep  = 16'h3FFF;
        s_axis_tvalid = 1'b0;
        s_axis_tlast  = 1'b1;
        have_base_ts  = 1'b0;
        base_ts_sec   = 0.0;
        line_num      = 0;
        test_count    = 0;
        sim_cycle     = 0;
        fallback_file_0 = "test_vector_dos.txt";
        fallback_file_1 = "./test_vector_dos.txt";
        fallback_file_2 = "D:/TinyML-CANBus-Detection-FPGA/RandomForest/Hardware_PYNQ/src/test_vector_dos.txt";

        input_file = "test_vector_dos.txt";
        if (!$value$plusargs("INPUT_FILE=%s", input_file))
            input_file = "test_vector_dos.txt";

        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        fd = $fopen(input_file, "r");
        if (fd == 0)
            fd = $fopen(fallback_file_0, "r");
        if (fd == 0)
            fd = $fopen(fallback_file_1, "r");
        if (fd == 0) begin
            input_file = fallback_file_2;
            fd = $fopen(input_file, "r");
        end

        if (fd == 0) begin
            $display("[ERROR] Cannot open input file. Tried:");
            $display("        1) %0s", input_file);
            $display("        2) %0s", fallback_file_0);
            $display("        3) %0s", fallback_file_1);
            $display("        4) %0s", fallback_file_2);
            $finish;
        end else begin
            while (!$feof(fd)) begin
                line_buf   = 0;
                label_text = 0;
                ts_sec     = 0.0;
                line_num   = line_num + 1;
                fgets_status = $fgets(line_buf, fd);

                if (fgets_status != 0) begin
                    parsed = $sscanf(
                        line_buf,
                        "%f,%h,%d,%h,%h,%h,%h,%h,%h,%h,%h,%s",
                        ts_sec,
                        arb_id_i,
                        data_len_i,
                        b0_i, b1_i, b2_i, b3_i, b4_i, b5_i, b6_i, b7_i,
                        label_text
                    );

                    if (parsed == 12) begin
                        if (!have_base_ts) begin
                            base_ts_sec  = ts_sec;
                            have_base_ts = 1'b1;
                        end

                        timestamp_us_i = $rtoi((ts_sec - base_ts_sec) * 1000000.0 + 0.5);
                        if (timestamp_us_i < 0)
                            timestamp_us_i = 0;

                        expected_attack = ((label_text == "T") || (label_text == "t")) ? 1 : 0;
                        test_count = test_count + 1;

                        run_single_test(
                            test_count,
                            timestamp_us_i,
                            arb_id_i,
                            data_len_i,
                            b0_i, b1_i, b2_i, b3_i, b4_i, b5_i, b6_i, b7_i,
                            expected_attack
                        );
                    end
                end
            end

            $fclose(fd);
        end
        repeat (10) @(posedge clk);
        $display("\n[+] Completed %0d tests from %0s", test_count, input_file);
        $finish;
    end

    always @(posedge clk) begin
        sim_cycle <= sim_cycle + 1;
    end

    task run_single_test;
        input integer test_num;
        input integer timestamp_us;
        input integer arb_id;
        input integer data_len;
        input integer b0, b1, b2, b3, b4, b5, b6, b7;
        input integer expected_is_attack;
        integer wait_count;
        begin
            while (core_busy) @(posedge clk);

            s_axis_tdata = 128'd0;
            s_axis_tdata[31:0]    = timestamp_us[31:0];
            s_axis_tdata[42:32]   = arb_id[10:0];
            s_axis_tdata[47:43]   = data_len[4:0];
            s_axis_tdata[55:48]   = b0[7:0];
            s_axis_tdata[63:56]   = b1[7:0];
            s_axis_tdata[71:64]   = b2[7:0];
            s_axis_tdata[79:72]   = b3[7:0];
            s_axis_tdata[87:80]   = b4[7:0];
            s_axis_tdata[95:88]   = b5[7:0];
            s_axis_tdata[103:96]  = b6[7:0];
            s_axis_tdata[111:104] = b7[7:0];

            s_axis_tkeep  = 16'h3FFF;
            s_axis_tlast  = 1'b1;
            s_axis_tvalid = 1'b1;
            wait_count = 0;
            handshake_cycle = -1;
            pre_start_cycle = -1;
            preprocess_done_cycle = -1;
            rf_start_cycle = -1;
            core_done_cycle = -1;
            result_valid_cycle = -1;
            e2e_cycles = -1;
            preprocess_cycles = -1;
            ipcore_cycles = -1;
            scale_done_cycle = -1;
            tree_start_issue_cycle = -1;
            classify_enter_cycle = -1;
            vote_enter_cycle = -1;
            scale_phase_cycles = -1;
            launch_gap_cycles = -1;
            traversal_cycles = -1;
            vote_tail_cycles = -1;
            slowest_tree_idx = -1;
            slowest_tree_cycles = -1;
            for (ti = 0; ti < 21; ti = ti + 1)
                tree_done_cycle[ti] = -1;

            $display("[TEST %0d] ts_us=%0d arb_id=0x%03h len=%0d exp=%s",
                     test_num, timestamp_us, arb_id[10:0], data_len,
                     expected_is_attack ? "ATTACK" : "NORMAL");

            while (!(s_axis_tvalid && s_axis_tready) && wait_count < 1000) begin
                @(posedge clk);
                wait_count = wait_count + 1;
            end

            if (!(s_axis_tvalid && s_axis_tready)) begin
                $display("[RESULT %0d] FAIL HANDSHAKE_TIMEOUT", test_num);
                s_axis_tvalid = 1'b0;
            end else begin
                handshake_cycle = sim_cycle;
                @(posedge clk);
                s_axis_tvalid = 1'b0;
                cycles_waited = 0;

                while (!result_valid && cycles_waited < 5000) begin
                    if (pre_start_cycle < 0 && dut.u_core.frame_accept)
                        pre_start_cycle = sim_cycle;
                    if (preprocess_done_cycle < 0 && dut.u_core.features_ready)
                        preprocess_done_cycle = sim_cycle;
                    if (rf_start_cycle < 0 && dut.u_core.rf_start)
                        rf_start_cycle = sim_cycle;
                    if (scale_done_cycle < 0 && dut.u_core.u_rf.scale_done)
                        scale_done_cycle = sim_cycle;
                    if (tree_start_issue_cycle < 0 && dut.u_core.u_rf.tree_start != 21'd0)
                        tree_start_issue_cycle = sim_cycle;
                    if (classify_enter_cycle < 0 && dut.u_core.u_rf.state == 2'd2)
                        classify_enter_cycle = sim_cycle;
                    if (vote_enter_cycle < 0 && dut.u_core.u_rf.state == 2'd3)
                        vote_enter_cycle = sim_cycle;
                    if (core_done_cycle < 0 && dut.u_core.done)
                        core_done_cycle = sim_cycle;
                    for (ti = 0; ti < 21; ti = ti + 1)
                        if (tree_done_cycle[ti] < 0 && dut.u_core.u_rf.tree_done[ti])
                            tree_done_cycle[ti] = sim_cycle;
                    @(posedge clk);
                    cycles_waited = cycles_waited + 1;
                end

                if (preprocess_done_cycle < 0 && dut.u_core.features_ready)
                    preprocess_done_cycle = sim_cycle;
                if (rf_start_cycle < 0 && dut.u_core.rf_start)
                    rf_start_cycle = sim_cycle;
                if (scale_done_cycle < 0 && dut.u_core.u_rf.scale_done)
                    scale_done_cycle = sim_cycle;
                if (tree_start_issue_cycle < 0 && dut.u_core.u_rf.tree_start != 21'd0)
                    tree_start_issue_cycle = sim_cycle;
                if (classify_enter_cycle < 0 && dut.u_core.u_rf.state == 2'd2)
                    classify_enter_cycle = sim_cycle;
                if (vote_enter_cycle < 0 && dut.u_core.u_rf.state == 2'd3)
                    vote_enter_cycle = sim_cycle;
                if (core_done_cycle < 0 && dut.u_core.done)
                    core_done_cycle = sim_cycle;
                if (result_valid_cycle < 0 && result_valid)
                    result_valid_cycle = sim_cycle;
                for (ti = 0; ti < 21; ti = ti + 1)
                    if (tree_done_cycle[ti] < 0 && dut.u_core.u_rf.tree_done[ti])
                        tree_done_cycle[ti] = sim_cycle;

                if (!result_valid) begin
                    $display("[RESULT %0d] FAIL RESULT_TIMEOUT", test_num);
                end else begin
                    e2e_cycles = result_valid_cycle - handshake_cycle;
                    preprocess_cycles = preprocess_done_cycle - pre_start_cycle;
                    ipcore_cycles = core_done_cycle - rf_start_cycle;
                    scale_phase_cycles = scale_done_cycle - rf_start_cycle;
                    launch_gap_cycles = classify_enter_cycle - scale_done_cycle;
                    traversal_cycles = vote_enter_cycle - classify_enter_cycle;
                    vote_tail_cycles = core_done_cycle - vote_enter_cycle;
                    for (ti = 0; ti < 21; ti = ti + 1) begin
                        if (tree_done_cycle[ti] > slowest_tree_cycles) begin
                            slowest_tree_cycles = tree_done_cycle[ti];
                            slowest_tree_idx = ti;
                        end
                    end
                    slowest_tree_cycles = slowest_tree_cycles - tree_start_issue_cycle;
                    hw_label = is_attack ? 1'b1 : 1'b0;
                    $display("[RESULT %0d] %s HW=%s EXP=%s E2E=%0d PRE=%0d IPCORE=%0d HWOUT[e2e=%0d ip=%0d pre=%0d valid=%0d ovf=%0d] SCALE=%0d LAUNCH=%0d TRAV=%0d VOTE=%0d SLOW_TREE=t%0d@%0d WAIT=%0d VOTES=%0d/%0d FEAT=arb:%0d len:%0d first:%0d last:%0d sum:%0d delta:%0d ERR=%0d",
                             test_num,
                             (hw_label == expected_is_attack) ? "PASS" : "FAIL",
                             hw_label ? "ATTACK" : "NORMAL",
                             expected_is_attack ? "ATTACK" : "NORMAL",
                              e2e_cycles, preprocess_cycles, ipcore_cycles,
                             e2e_cycles_hw, ipcore_cycles_hw,
                             preprocess_cycles_hw, latency_valid_hw,
                             latency_overflow_hw,
                             scale_phase_cycles, launch_gap_cycles, traversal_cycles,
                             vote_tail_cycles, slowest_tree_idx, slowest_tree_cycles,
                             cycles_waited,
                             attack_votes, normal_votes,
                             dut.u_core.u_preprocess.arb_id_dec,
                             dut.u_core.u_preprocess.data_length,
                             dut.u_core.u_preprocess.first_byte,
                             dut.u_core.u_preprocess.last_byte,
                             dut.u_core.u_preprocess.byte_sum,
                             dut.u_core.u_preprocess.time_delta,
                             error);
                end
            end

            repeat (4) @(posedge clk);
        end
    endtask
endmodule
