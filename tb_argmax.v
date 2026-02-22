`timescale 1ns/1ps

module tb_argmax;

    reg clk;
    reg rst;
    reg start;

    reg  signed [319:0] in_bus;

    wire [3:0] predicted_class;
    wire signed [31:0] max_value;
    wire done;

    integer i;

    // ===============================
    // Instantiate DUT
    // ===============================
    argmax #(.SIZE(10)) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .in_bus(in_bus),
        .predicted_class(predicted_class),
        .max_value(max_value),
        .done(done)
    );

    // Clock 10ns
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        start = 0;
        in_bus = 0;

        #20 rst = 0;

        // ===================================
        // Test vector
        // ===================================
        // 10 giá trị FC output
        // index: 0  1   2   3   4   5   6   7   8   9
        // value: -10  25  3  99  -7  50  1  60  12  5
        //
        // max = 99, index = 3

        in_bus[31:0]    = -10;
        in_bus[63:32]   = 25;
        in_bus[95:64]   = 3;
        in_bus[127:96]  = 99;
        in_bus[159:128] = -7;
        in_bus[191:160] = 50;
        in_bus[223:192] = 1;
        in_bus[255:224] = 60;
        in_bus[287:256] = 12;
        in_bus[319:288] = 5;

        #20;
        start = 1;
        #10;
        start = 0;

        wait(done);

        $display("Predicted class = %d", predicted_class);
        $display("Max value       = %d", max_value);

        if (predicted_class == 3 && max_value == 99)
            $display("ARGMAX PASS ✅");
        else
            $display("ARGMAX FAIL ❌");

        #20;
        $finish;
    end

endmodule
