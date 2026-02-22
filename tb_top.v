`timescale 1ns/1ps

module tb_top;

    reg clk;
    reg rst;
    reg start;

    wire done;
    wire [3:0] predict;

    // =====================================================
    // DUT
    // =====================================================
    cnn_top dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done),
        .predict(predict)
    );

    // =====================================================
    // CLOCK 10ns
    // =====================================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // =====================================================
    // RESET + START SEQUENCE
    // =====================================================
    initial begin
        rst   = 1;
        start = 0;

        #20;
        rst = 0;

        #20;
        start = 1;
        #10;
        start = 0;
    end

    // =====================================================
    // WAIT DONE → DISPLAY → FINISH
    // =====================================================
    initial begin
        // ĐỢI reset xong
        @(negedge rst);

        // ĐỢI CNN chạy xong
        @(posedge done);

        // LÚC NÀY predict ĐÃ HỢP LỆ
        $display("=================================");
        $display(" CNN DONE ");
        $display(" PREDICT = %0d", predict);
        $display("=================================");

        #20;
        $finish;
    end

endmodule
