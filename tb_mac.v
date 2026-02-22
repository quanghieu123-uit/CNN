module tb_mac;
    reg signed [7:0] a, b;
    reg signed [15:0] acc;
    wire signed [15:0] out;

    mac_q7 dut(a, b, acc, out);

    initial begin
        a = 8'sd64;   // 0.5
        b = 8'sd64;   // 0.5
        acc = 0;
        #10;
        $display("out = %d", out); // expect ~4096
        $stop;
    end
endmodule

