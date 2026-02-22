`timescale 1ns/1ps

module tb_conv_layer_3x3;

    reg clk;
    reg rst;
    reg start;
    wire done;

    // Instantiate DUT
    conv_layer_3x3 dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done)
    );

    // Clock 10ns
    always #5 clk = ~clk;

    integer i;
    integer outfile;

    initial begin
        clk = 0;
        rst = 1;
        start = 0;

        // Reset
        #20;
        rst = 0;

        // Load memories
        $readmemh("verilog_mem/image.mem", dut.img_mem);
        $readmemh("verilog_mem/img.mem", dut.ker);

        $display("[TB] Image & Kernel loaded");

        // Start đúng 1 clock
        @(posedge clk);
        start = 1;

        @(posedge clk);
        start = 0;

        // Chờ done lên mức 1
        @(posedge done);

        $display("[TB] Convolution Done");

        // Dump output
        outfile = $fopen("verilog_feature_map.txt", "w");

        for (i = 0; i < 676; i = i + 1) begin
            $fdisplay(outfile, "%d", dut.out_mem[i]);
        end

        $fclose(outfile);

        $display("[TB] Feature map saved to verilog_feature_map.txt");

        #20;
        $finish;
    end

endmodule
