module mac_q7 (
    input  signed [7:0] a,
    input  signed [7:0] b,
    input  signed [15:0] acc_in,
    output signed [15:0] acc_out
);
    wire signed [15:0] mul;
    assign mul = a * b;
    assign acc_out = acc_in + mul;
endmodule

