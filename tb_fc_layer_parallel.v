`timescale 1ns/1ps

module tb_fc_layer_parallel;

    parameter IN_SIZE  = 169;
    parameter OUT_SIZE = 10;

    reg clk;
    reg rst;
    reg start;

    wire done;
    wire signed [319:0] out_bus;

    fc_layer_parallel #(
        .IN_SIZE(IN_SIZE),
        .OUT_SIZE(OUT_SIZE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .done(done),
        .out_bus(out_bus)
    );

    // Clock
    always #5 clk = ~clk;

    integer i;
    integer file;

    initial
    begin
        clk   = 0;
        rst   = 1;
        start = 0;

        #20;
        rst = 0;

        #20;
        start = 1;

        #10;
        start = 0;

        // Đợi xong
        wait(done);

        // ============================
        // Ghi file output
        // ============================
        file = $fopen("verilog_fc_out.txt", "w");

        for (i = 0; i < OUT_SIZE; i = i + 1)
        begin
            $fdisplay(file, "%0d",
                $signed(out_bus[i*32 +: 32]));
        end

        $fclose(file);

        $display("Output written to verilog_fc_out.txt");
        $finish;
    end

endmodule
