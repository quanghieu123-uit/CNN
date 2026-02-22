`timescale 1ns/1ps

module tb_cnn_top;

    reg clk;
    reg rst;
    reg start;

    wire [3:0] predicted_class;
    wire cnn_done;

    cnn_top dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .predicted_class(predicted_class),
        .cnn_done(cnn_done)
    );

    always #5 clk = ~clk;

    initial begin

        clk   = 0;
        rst   = 1;
        start = 0;

        #20 rst = 0;

        // ============================================
        // LOAD IMAGE + KERNEL
        // ============================================

        $readmemh("verilog_mem/image.mem",
                  dut.conv_inst.img_mem);

        $readmemh("verilog_mem/conv1_w.mem",
                  dut.conv_inst.ker);

        // Load FC weights
        $readmemh("verilog_mem/fc1_w.mem",
                  dut.fc_inst.weight_mem);

        // Nếu có bias:
        // $readmemh("verilog_mem/bias.mem",
        //           dut.fc_inst.bias_mem);

        #20;

        $display("Starting FULL CNN...");

        start = 1;
        #10;
        start = 0;

        wait(cnn_done);

        $display("=================================");
        $display("CNN DONE");
        $display("Predicted class = %d", predicted_class);
        $display("=================================");

        #20;
        $finish;
    end

endmodule