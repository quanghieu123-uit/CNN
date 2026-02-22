`timescale 1ns/1ps

module tb_relu;

    reg signed [31:0] in_mem  [0:675];
    reg signed [31:0] out_mem [0:675];

    integer i;
    integer infile;
    integer outfile;
    integer temp;

    initial begin

        // Mở file decimal trực tiếp
        infile = $fopen("verilog_feature_map.txt","r");

        for (i = 0; i < 676; i = i + 1) begin
            $fscanf(infile,"%d\n", temp);
            in_mem[i] = temp;
        end

        $fclose(infile);

        // ReLU
        for (i = 0; i < 676; i = i + 1) begin
            if (in_mem[i] < 0)
                out_mem[i] = 0;
            else
                out_mem[i] = in_mem[i];
        end

        // Ghi file
        outfile = $fopen("verilog_relu_out.txt","w");

        for (i = 0; i < 676; i = i + 1)
            $fdisplay(outfile,"%d", out_mem[i]);

        $fclose(outfile);

        $display("ReLU Done");
        $finish;
    end

endmodule
