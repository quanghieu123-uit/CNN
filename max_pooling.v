module max_pooling(
    input clk,
    input reset,
    input start,
    output reg done,
    input wire [11:0] src1_start_address,
    output reg [11:0] sram_address_1,   
    input wire signed [15:0] sram_readdata_1,
    output wire sram_write,
    input wire [5:0] src1_row_size,
    input wire [5:0] src1_col_size,
    input wire [5:0] src2_row_size,
    input wire [5:0] src2_col_size,
    input wire [11:0] dest_start_address,
    output reg [11:0] dest_address,
    output reg signed [15:0] dest_writedata,
    output reg dest_write_en
);

    reg [5:0] row_count;
    reg [5:0] col_count;
    reg [5:0] row_index;
    reg [5:0] col_index;
    reg signed [15:0] max_pool = -32768; // Initialize to minimum 16-bit signed value
    wire signed [5:0] dim;
    reg [3:0] state = 4'd2;
    reg [8:0] val = 9'd0; // Increased to handle 507 values (3 * 169)
    reg [1:0] channel_count = 2'd0; // Track current feature map (0, 1, 2)

    assign sram_write = 1'b0;
    assign dim = (src1_col_size / src2_col_size); // dim = 26/2 = 13

    always @(posedge clk) begin
        if (reset) begin
            state <= 4'd0;
            row_count <= 6'd0;
            col_count <= 6'd0;
            row_index <= 6'd0;
            col_index <= 6'd0;
            sram_address_1 <= src1_start_address;
            dest_address <= dest_start_address;
            done <= 1'b0;
            val <= 9'd0;
            channel_count <= 2'd0;
            max_pool <= -32768;
            dest_write_en <= 1'b0;
        end
        else begin
            case (state)
					 4'd0: begin //Bat dau hoat dong
                    if (start == 1'b1) begin
                        state <= 4'd0;
                        dest_write_en <= 1'b0;
                        done <= 1'b0;
                    end
                    else begin
                        dest_write_en <= 1'b0;
                        row_count <= 6'd0;
                        col_count <= 6'd0;
                        row_index <= 6'd0;
                        col_index <= 6'd0;
                        sram_address_1 <= src1_start_address;
                        dest_address <= dest_start_address;
                    end
                end
                4'd1: begin //Khoi tao tien trinh moi
                    sram_address_1 <= src1_start_address;
                    dest_address <= dest_start_address;
                    max_pool <= -32768;
                    val <= 9'd0;
                    channel_count <= 2'd0;
                    row_count <= 6'd0;
                    col_count <= 6'd0;
                    state <= 4'd2;
                end
                4'd2: begin //Tim gia tri lon nhat cho kernel 2x2
                    if (row_count < src2_row_size - 1) begin
                        sram_address_1 <= sram_address_1 + 12'd1;
                        row_count <= row_count + 6'd1;
                        if ($signed(sram_readdata_1) > $signed(max_pool))
                            max_pool <= $signed(sram_readdata_1);
                        dest_write_en <= 1'b0;
                    end
                    else if (col_count < src2_col_size - 1) begin
                        sram_address_1 <= sram_address_1 + src1_row_size - 1;
                        col_count <= col_count + 6'd1;
                        row_count <= 6'd0;
                        if ($signed(sram_readdata_1) > $signed(max_pool))
                            max_pool <= $signed(sram_readdata_1);
                        dest_write_en <= 1'b0;
                    end
                    else begin
                        dest_write_en <= 1'b0;
                        if ($signed(sram_readdata_1) > $signed(max_pool))
                            max_pool <= $signed(sram_readdata_1);
                        state <= 4'd3;
                    end
                end
                4'd3: begin //Ghi ket qua va chuan bi cho lop max pooling tiep theo
                    sram_address_1 <= sram_address_1 - src1_row_size - 1 + src2_row_size;
                    dest_writedata <= $signed(max_pool);
                    dest_write_en <= 1'b1;
                    dest_address <= dest_address + 12'd1;
                    val <= val + 9'd1;
                    row_count <= 6'd0;
                    col_count <= 6'd0;
                    max_pool <= -32768;

                    if (val == (dim * dim) - 1) begin
                        if (channel_count < 2) begin
                            // Move to next feature map
                            channel_count <= channel_count + 2'd1;
                            val <= 9'd0;
                            sram_address_1 <= src1_start_address + (channel_count + 2'd1) * (src1_row_size * src1_col_size);
                            state <= 4'd1;
                        end
                        else begin
                            // All 3 feature maps processed
                            state <= 4'd4;
                        end
                    end
                    else begin
                        if (val % dim == 0)
                            sram_address_1 <= sram_address_1 + 12'd1;
                        else
                            sram_address_1 <= sram_address_1 - src1_row_size - 1 + src2_row_size;
                        state <= 4'd1;
                    end
                end
                4'd4: begin //Hoan thanh
                    done <= 1'b1;
                    dest_write_en <= 1'b0;
                end
                default: begin
                    row_count <= 6'd0;
                    col_count <= 6'd0;
                    row_index <= 6'd0;
                    col_index <= 6'd0;
                    sram_address_1 <= src1_start_address;
                    dest_address <= dest_start_address;
                    done <= 1'b0;
                end
            endcase
        end
    end
endmodule