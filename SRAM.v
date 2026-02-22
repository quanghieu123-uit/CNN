module SRAM_IMAGE (
    input  wire        clk,
    input  wire [9:0]   addr,   // đủ cho 0..783
    output reg signed [7:0] dout
);

    reg signed [7:0] image_mem [0:783];

    // Load file lúc bắt đầu mô phỏng
    initial begin
        $readmemh("verilog_mem/image.mem", image_mem);
        $display("[SRAM] image.mem loaded");
    end

    // Read sync
    always @(posedge clk) begin
        dout <= image_mem[addr];
    end

endmodule
