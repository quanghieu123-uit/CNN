module conv_layer_3x3 (
    input clk,
    input rst,
    input start,
    output reg done
);

    parameter IMG_W = 28;
    parameter OUT_W = 26;

    // ===================================
    // Memories
    // ===================================
    reg signed [7:0]  img_mem [0:783];
    reg signed [31:0] out_mem [0:675];
    reg signed [7:0]  ker [0:8];

    // ===================================
    // Counters
    // ===================================
    reg [5:0] row;
    reg [5:0] col;

    reg [9:0] base_addr;

    // ===================================
    // Window wires
    // ===================================
    wire signed [7:0] img0 = img_mem[base_addr];
    wire signed [7:0] img1 = img_mem[base_addr + 1];
    wire signed [7:0] img2 = img_mem[base_addr + 2];

    wire signed [7:0] img3 = img_mem[base_addr + IMG_W];
    wire signed [7:0] img4 = img_mem[base_addr + IMG_W + 1];
    wire signed [7:0] img5 = img_mem[base_addr + IMG_W + 2];

    wire signed [7:0] img6 = img_mem[base_addr + IMG_W*2];
    wire signed [7:0] img7 = img_mem[base_addr + IMG_W*2 + 1];
    wire signed [7:0] img8 = img_mem[base_addr + IMG_W*2 + 2];

    // ===================================
    // Conv unit
    // ===================================
    reg start_conv;
    wire signed [31:0] conv_out;
    wire conv_done;

    conv_unit u_conv (
        .clk(clk),
        .rst(rst),
        .start(start_conv),

        .img0(img0), .img1(img1), .img2(img2),
        .img3(img3), .img4(img4), .img5(img5),
        .img6(img6), .img7(img7), .img8(img8),

        .ker0(ker[0]), .ker1(ker[1]), .ker2(ker[2]),
        .ker3(ker[3]), .ker4(ker[4]), .ker5(ker[5]),
        .ker6(ker[6]), .ker7(ker[7]), .ker8(ker[8]),

        .out_raw(conv_out),
        .done(conv_done)
    );

    // ===================================
    // FSM state encoding
    // ===================================
    reg [2:0] state;

    parameter IDLE       = 3'd0;
    parameter LOAD_ADDR  = 3'd1;
    parameter START_CONV = 3'd2;
    parameter WAIT_DONE  = 3'd3;
    parameter WRITE_OUT  = 3'd4;
    parameter NEXT_PIXEL = 3'd5;
    parameter FINISH     = 3'd6;

    // ===================================
    // FSM
    // ===================================
    always @(posedge clk or posedge rst)
    begin
        if (rst) begin
            state <= IDLE;
            row <= 0;
            col <= 0;
            base_addr <= 0;
            start_conv <= 0;
            done <= 0;
        end
        else begin

            start_conv <= 0;
            done <= 0;

            case (state)

                IDLE: begin
                    if (start) begin
                        row <= 0;
                        col <= 0;
                        state <= LOAD_ADDR;
                    end
                end

                LOAD_ADDR: begin
                    base_addr <= row * IMG_W + col;
                    state <= START_CONV;
                end

                START_CONV: begin
                    start_conv <= 1;
                    state <= WAIT_DONE;
                end

                WAIT_DONE: begin
                    if (conv_done)
                        state <= WRITE_OUT;
                end

                WRITE_OUT:
		    begin
    			// 🔥 SCALE Q7
    		        out_mem[row * OUT_W + col] <= conv_out >>> 7;
    			state <= NEXT_PIXEL;
		    end

                NEXT_PIXEL: begin
                    if (col < OUT_W - 1) begin
                        col <= col + 1;
                        state <= LOAD_ADDR;
                    end
                    else begin
                        col <= 0;
                        if (row < OUT_W - 1) begin
                            row <= row + 1;
                            state <= LOAD_ADDR;
                        end
                        else begin
                            state <= FINISH;
                        end
                    end
                end

                FINISH: begin
                    done <= 1;
                    state <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
