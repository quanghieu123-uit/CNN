module cnn_top (
    input  wire clk,
    input  wire rst,
    input  wire start,
    output wire [3:0] predicted_class,
    output wire cnn_done
);

    wire conv_done;
    wire pool_done;
    wire fc_done;
    wire argmax_done;

    reg  conv_start;
    reg  pool_start;
    reg  fc_start;
    reg  argmax_start;

    wire signed [319:0] fc_bus;
    wire [3:0] argmax_class;

    assign predicted_class = argmax_class;

    // =====================================================
    // INSTANCES
    // =====================================================

    conv_layer_3x3 conv_inst (
        .clk(clk),
        .rst(rst),
        .start(conv_start),
        .done(conv_done)
    );

    maxpool_2x2 pool_inst (
        .clk(clk),
        .rst(rst),
        .start(pool_start),
        .done(pool_done)
    );

    fc_layer_parallel fc_inst (
        .clk(clk),
        .rst(rst),
        .start(fc_start),
        .done(fc_done),
        .out_bus(fc_bus)
    );

    argmax #(.SIZE(10)) argmax_inst (
        .clk(clk),
        .rst(rst),
        .start(argmax_start),
        .in_bus(fc_bus),
        .predicted_class(argmax_class),
        .max_value(),
        .done(argmax_done)
    );

    // =====================================================
    // FSM
    // =====================================================

    localparam IDLE     = 3'd0;
    localparam RUN_CONV = 3'd1;
    localparam RUN_POOL = 3'd2;
    localparam RUN_FC   = 3'd3;
    localparam RUN_ARG  = 3'd4;
    localparam DONE     = 3'd5;

    reg [2:0] state;
    integer i;

    assign cnn_done = (state == DONE);

    always @(posedge clk or posedge rst)
    begin
        if (rst) begin
            state <= IDLE;
            conv_start   <= 0;
            pool_start   <= 0;
            fc_start     <= 0;
            argmax_start <= 0;
        end
        else begin

            conv_start   <= 0;
            pool_start   <= 0;
            fc_start     <= 0;
            argmax_start <= 0;

            case(state)

            IDLE:
                if (start) begin
                    conv_start <= 1;
                    state <= RUN_CONV;
                end

            RUN_CONV:
                if (conv_done) begin

                    // ReLU inline
                    for (i = 0; i < 676; i = i + 1)
                        if (conv_inst.out_mem[i] < 0)
                            pool_inst.in_mem[i] <= 0;
                        else
                            pool_inst.in_mem[i] <= conv_inst.out_mem[i];

                    pool_start <= 1;
                    state <= RUN_POOL;
                end

            RUN_POOL:
                if (pool_done) begin

                    // 🔥 SCALE ĐÚNG TRƯỚC FC (Q7 giữ nguyên)
                    for (i = 0; i < 169; i = i + 1)
                        fc_inst.in_mem[i] <= pool_inst.out_mem[i];

                    fc_start <= 1;
                    state <= RUN_FC;
                end

            RUN_FC:
                if (fc_done) begin
                    argmax_start <= 1;
                    state <= RUN_ARG;
                end

            RUN_ARG:
                if (argmax_done)
                    state <= DONE;

            DONE:
                state <= IDLE;

            endcase
        end
    end

endmodule