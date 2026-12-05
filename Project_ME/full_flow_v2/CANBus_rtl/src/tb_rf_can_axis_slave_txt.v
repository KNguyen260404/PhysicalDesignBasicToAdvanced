`timescale 1ns/1ps

module tb_rf_can_axis_slave_txt;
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
    wire [17:0] dbg_status;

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

    reg [8*256-1:0] line_buf;
    reg [8*8-1:0]   label_text;
    reg [8*256-1:0] input_file;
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
        .dbg_status(dbg_status)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n        = 1'b0;
        s_axis_tdata = 128'd0;
        s_axis_tkeep = 16'h3FFF;
        s_axis_tvalid = 1'b0;
        s_axis_tlast  = 1'b1;
        have_base_ts  = 1'b0;
        base_ts_sec   = 0.0;
        line_num      = 0;
        test_count    = 0;
        input_file    = "test_vector_dos.txt";
        if (!$value$plusargs("INPUT_FILE=%s", input_file))
            input_file = "test_vector_dos.txt";

        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        fd = $fopen(input_file, "r");
        if (fd == 0) begin
            $display("[ERROR] Cannot open input file: %0s", input_file);
            $finish;
        end

        while (!$feof(fd)) begin
            line_buf = 0;
            label_text = 0;
            ts_sec = 0.0;
            line_num = line_num + 1;
            fgets_status = $fgets(line_buf, fd);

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

        $fclose(fd);
        repeat (10) @(posedge clk);
        $display("\n[+] Completed %0d tests from %0s", test_count, input_file);
        $finish;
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
                @(posedge clk);
                s_axis_tvalid = 1'b0;
                cycles_waited = 0;

                while (!result_valid && cycles_waited < 5000) begin
                    @(posedge clk);
                    cycles_waited = cycles_waited + 1;
                end

                if (!result_valid) begin
                    $display("[RESULT %0d] FAIL RESULT_TIMEOUT", test_num);
                end else begin
                    hw_label = is_attack ? 1'b1 : 1'b0;
                    $display("[RESULT %0d] %s HW=%s EXP=%s VOTES=%0d/%0d CYCLES=%0d FEAT=arb:%0d len:%0d first:%0d last:%0d sum:%0d delta:%0d ERR=%0d",
                             test_num,
                             (hw_label == expected_is_attack) ? "PASS" : "FAIL",
                             hw_label ? "ATTACK" : "NORMAL",
                             expected_is_attack ? "ATTACK" : "NORMAL",
                             attack_votes, normal_votes, cycles_waited,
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
