module relu (
    input  signed [31:0] din,
    output signed [31:0] dout
);

    assign dout = (din[31] == 1'b1) ? 32'd0 : din;

endmodule
