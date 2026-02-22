`timescale 1ns/1ps

module tb_SRAM2;

    reg clk;
    reg [9:0] addr;
    wire signed [7:0] dout;

    // DUT
    SRAM_IMAGE dut (
        .clk(clk),
        .addr(addr),
        .dout(dout)
    );

    // Clock 100 MHz
    always #5 clk = ~clk;

    initial begin
        clk  = 0;
        addr = 0;

        // Chờ SRAM load xong
        #20;

        // ===== TEST PIXELS =====
        addr = 0;
        #10 $display("pixel[0]   = %d", dout);

        addr = 1;
        #10 $display("pixel[1]   = %d", dout);

        addr = 2;
        #10 $display("pixel[2]   = %d", dout);

        addr = 10;
        #10 $display("pixel[10]  = %d", dout);

        addr = 100;
        #10 $display("pixel[100] = %d", dout);

        addr = 783;
        #10 $display("pixel[783] = %d", dout);

        $display("=== SRAM TEST DONE ===");
        $finish;
    end

endmodule
