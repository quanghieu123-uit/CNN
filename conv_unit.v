module conv_unit (
    input clk,
    input rst,
    input start,

    // 9 pixels
    input  signed [7:0] img0, img1, img2,
    input  signed [7:0] img3, img4, img5,
    input  signed [7:0] img6, img7, img8,

    // 9 weights
    input  signed [7:0] ker0, ker1, ker2,
    input  signed [7:0] ker3, ker4, ker5,
    input  signed [7:0] ker6, ker7, ker8,

    output reg signed [31:0] out_raw,
    output reg done
);

    // ==========================
    // Internal registers
    // ==========================
    reg [3:0] cnt;
    reg running;
    reg signed [31:0] acc;

    reg signed [7:0] pixel;
    reg signed [7:0] weight;

    // ==========================
    // Select pixel/weight
    // ==========================
    always @(*) begin
        case (cnt)
            4'd0: begin pixel = img0; weight = ker0; end
            4'd1: begin pixel = img1; weight = ker1; end
            4'd2: begin pixel = img2; weight = ker2; end
            4'd3: begin pixel = img3; weight = ker3; end
            4'd4: begin pixel = img4; weight = ker4; end
            4'd5: begin pixel = img5; weight = ker5; end
            4'd6: begin pixel = img6; weight = ker6; end
            4'd7: begin pixel = img7; weight = ker7; end
            4'd8: begin pixel = img8; weight = ker8; end
            default: begin pixel = 0; weight = 0; end
        endcase
    end

    // ==========================
    // Sequential MAC FSM
    // ==========================
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt     <= 0;
            running <= 0;
            done    <= 0;
            acc     <= 0;
            out_raw <= 0;
        end
        else begin
            done <= 0;

            // Start new convolution
            if (start && !running) begin
                running <= 1;
                cnt     <= 0;
                acc     <= 0;     // ⭐ reset accumulator mỗi pixel
            end

            // Running MAC
            else if (running) begin
                acc <= acc + pixel * weight;

                if (cnt == 4'd8) begin
                    out_raw <= acc + pixel * weight; // final sum
                    done    <= 1;
                    running <= 0;
                end
                else begin
                    cnt <= cnt + 1;
                end
            end
        end
    end

endmodule
