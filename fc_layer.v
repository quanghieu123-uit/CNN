module fc_layer #(
    parameter IN = 75,
    parameter OUT = 32
)(
    input clk,
    input rst,
    input start,

    input signed [7:0]  din,
    input signed [7:0]  w,

    output reg signed [15:0] dout,
    output reg done
);

    reg [9:0] idx;
    reg signed [15:0] acc;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            idx <= 0;
            acc <= 0;
            done <= 0;
        end else if (start) begin
            idx <= 0;
            acc <= 0;
            done <= 0;
        end else if (idx < IN) begin
            acc <= acc + din * w;
            idx <= idx + 1;
        end else begin
            dout <= acc >>> 7;
            done <= 1;
        end
    end
endmodule

