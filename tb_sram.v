`timescale 1ns/1ps

module tb_sram;

  reg clk;
  reg [9:0] addr;
  wire [7:0] data_out;

  // giả lập SRAM đơn giản
  reg [7:0] sram [0:1023];

  // clock 10ns
  always #5 clk = ~clk;

  initial begin
    clk = 0;

    // load dữ liệu ảnh
    $readmemb("D:/CE433_SoC/CNN_make_by_out_team/img_1.mem", sram);

    // đọc thử vài địa chỉ
    addr = 0;
    #10;
    $display("SRAM[0] = %d", sram[0]);

    addr = 1;
    #10;
    $display("SRAM[1] = %d", sram[1]);

    addr = 100;
    #10;
    $display("SRAM[100] = %d", sram[100]);

    #100;
    $finish;
  end

endmodule

