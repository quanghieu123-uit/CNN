module maxpool_2x2 (
    input clk,
    input rst,
    input start,
    output reg done
);

    // ==================================
    // Parameters
    // ==================================
    parameter IN_W  = 26;
    parameter OUT_W = 13;

    // ==================================
    // Memories
    // ==================================
    reg signed [31:0] in_mem  [0:675];
    reg signed [31:0] out_mem [0:168];

    // ==================================
    // Counters
    // ==================================
    reg [5:0] row;
    reg [5:0] col;

    // ==================================
    // Internal registers
    // ==================================
    reg signed [31:0] a, b, c, d;
    reg signed [31:0] max_val;

    reg [2:0] state;

    // ==================================
    // FSM states
    // ==================================
    parameter IDLE   = 3'd0;
    parameter LOAD   = 3'd1;
    parameter WRITE  = 3'd2;
    parameter NEXT_S = 3'd3;
    parameter FINISH = 3'd4;

    // ==================================
    // FSM
    // ==================================
    always @(posedge clk or posedge rst)
    begin
        if (rst)
        begin
            state <= IDLE;
            done  <= 0;
            row   <= 0;
            col   <= 0;
        end
        else
        begin

            done <= 0;   // default mỗi chu kỳ

            case (state)

                // =========================
                IDLE:
                begin
                    if (start)
                    begin
                        row   <= 0;
                        col   <= 0;
                        state <= LOAD;
                    end
                end

                // =========================
                LOAD:
                begin
                    a <= in_mem[row*IN_W + col];
                    b <= in_mem[row*IN_W + col + 1];
                    c <= in_mem[(row+1)*IN_W + col];
                    d <= in_mem[(row+1)*IN_W + col + 1];

                    state <= WRITE;
                end

                // =========================
                WRITE:
                begin
                    // tính max trực tiếp
                    if (a > b)
                        max_val = a;
                    else
                        max_val = b;

                    if (c > max_val)
                        max_val = c;

                    if (d > max_val)
                        max_val = d;

                    out_mem[(row>>1)*OUT_W + (col>>1)] <= max_val;

                    state <= NEXT_S;
                end

                // =========================
                NEXT_S:
                begin
                    if (col < (IN_W-2))
                    begin
                        col   <= col + 2;
                        state <= LOAD;
                    end
                    else
                    begin
                        col <= 0;

                        if (row < (IN_W-2))
                        begin
                            row   <= row + 2;
                            state <= LOAD;
                        end
                        else
                        begin
                            state <= FINISH;
                        end
                    end
                end

                // =========================
                FINISH:
                begin
                    done  <= 1;
                    state <= IDLE;
                end

                default:
                    state <= IDLE;

            endcase
        end
    end

endmodule
