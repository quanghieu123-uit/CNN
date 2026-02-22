module conv3x3 (
    input clk,
    input rst,
    input start,

    input  signed [7:0] pixel,
    input  signed [7:0] weight,

    output reg signed [31:0] out,
    output reg done
);

    reg [3:0] cnt;
    reg signed [31:0] acc;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt  <= 0;
            acc  <= 0;
            done <= 0;
            out  <= 0;
        end
        else if (start) begin
            cnt  <= 0;
            acc  <= 0;
            done <= 0;
        end
        else if (cnt < 9) begin
            acc <= acc + pixel * weight;
            cnt <= cnt + 1;

            // ===== CHỐT KẾT QUẢ Ở MAC THỨ 9 =====
            if (cnt == 8) begin
                out  <= acc + pixel * weight;
                done <= 1;
            end
        end
        else begin
            done <= 0;   // tránh treo done
        end
    end
endmodule
