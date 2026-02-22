`timescale 1ns/1ps

module tb_conv_unit;

    // =====================
    // Clock / control
    // =====================
    reg clk;
    reg rst;
    reg start;
    wire done;

    // =====================
    // Image & kernel (Q7)
    // =====================
    reg signed [7:0] image [0:8];
    reg signed [7:0] kernel[0:8];

    // =====================
    // DUT outputs
    // =====================
    wire signed [31:0] out_raw;

    // =====================
    // DUT
    // =====================
    conv_unit dut (
        .clk(clk),
        .rst(rst),
        .start(start),

        .img0(image[0]), .img1(image[1]), .img2(image[2]),
        .img3(image[3]), .img4(image[4]), .img5(image[5]),
        .img6(image[6]), .img7(image[7]), .img8(image[8]),

        .ker0(kernel[0]), .ker1(kernel[1]), .ker2(kernel[2]),
        .ker3(kernel[3]), .ker4(kernel[4]), .ker5(kernel[5]),
        .ker6(kernel[6]), .ker7(kernel[7]), .ker8(kernel[8]),

        .out_raw(out_raw),
        .done(done)
    );

    // =====================
    // Clock 100 MHz
    // =====================
    always #5 clk = ~clk;

    // =====================
    // INIT
    // =====================
    initial begin
        clk   = 0;
        rst   = 1;
        start = 0;

        // Load data
        $readmemh("verilog_mem/image.mem", image);
        $readmemh("verilog_mem/img.mem",   kernel);

        $display("[TB] image.mem & img.mem loaded");

        // Reset
        #20 rst = 0;

        // Start convolution
        #10 start = 1;
        #10 start = 0;

        // Wait for done
        wait(done);

        // Print result
        $display("=================================");
        $display("VERILOG CONV_UNIT RAW = %d", out_raw);
        $display("VERILOG CONV_UNIT Q7  = %d", out_raw >>> 7);
        $display("=================================");

        #10 $finish;
    end

endmodule
