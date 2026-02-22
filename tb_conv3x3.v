`timescale 1ns/1ps

module tb_conv3x3;

    // signals
    reg clk;
    reg rst;
    reg start;
    reg signed [7:0] pixel;
    reg signed [7:0] weight;
    wire signed [31:0] out;
    wire done;

    // memories
    reg signed [7:0] image_mem [0:783];
    reg signed [7:0] kernel_mem [0:8];

    integer i;

    // DUT
    conv3x3 dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .pixel(pixel),
        .weight(weight),
        .out(out),
        .done(done)
    );

    // clock 100MHz
    always #5 clk = ~clk;

    // =========================
    // TEST SEQUENCE
    // =========================
    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        pixel = 0;
        weight = 0;

        $readmemh("verilog_mem/image.mem", image_mem);
        $readmemh("verilog_mem/conv1_w.mem", kernel_mem);

        #20 rst = 0;

        // preload first pixel BEFORE start
        pixel  = image_mem[0];
        weight = kernel_mem[0];

        @(posedge clk);
        start = 1;

        @(posedge clk);
        start = 0;

        for (i = 1; i < 9; i = i + 1) begin
            @(posedge clk);
            pixel  = image_mem[(i/3)*28 + (i%3)];
            weight = kernel_mem[i];
        end

        wait(done);

        $display("=================================");
        $display(" VERILOG RAW MAC = %d", out);
        $display(" PYTHON  RAW MAC = -11286");
        $display("=================================");

        #10 $finish;
    end

endmodule
