`timescale 1ns/1ps

module tb_maxpool_2x2;

    reg clk;
    reg rst;
    reg start;
    wire done;

    integer i;
    integer outfile;

    // DUT
    maxpool_2x2 dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        start = 0;

        #20 rst = 0;

        // Load input feature map (26x26)
        $readmemh("relu_feature_map.mem", dut.in_mem);

        #20;
        start = 1;
        #10;
        start = 0;

        wait(done);

        outfile = $fopen("verilog_pool_out.txt","w");

        for (i = 0; i < 169; i = i + 1) begin
            $fdisplay(outfile,"%d", dut.out_mem[i]);
        end

        $fclose(outfile);

        $display("MaxPool Done");
        #20;
        $finish;
    end

endmodule
