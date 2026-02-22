module fc_layer_parallel
#(
    parameter IN_SIZE  = 169,
    parameter OUT_SIZE = 10
)
(
    input  wire clk,
    input  wire rst,
    input  wire start,

    output reg  done,
    output reg signed [319:0] out_bus
);

    // =====================================================
    // Memories
    // =====================================================

    // ⚠ in_mem sẽ được ghi từ cnn_top
    reg signed [31:0] in_mem     [0:IN_SIZE-1];

    // weight load từ file
    reg signed [7:0]  weight_mem [0:(OUT_SIZE*IN_SIZE)-1];

    initial begin
        $readmemh("verilog_mem/fc1_w.mem", weight_mem);
    end

    // =====================================================
    // Internal
    // =====================================================

    reg signed [63:0] acc [0:OUT_SIZE-1];

    reg [1:0] state;
    reg [8:0] index;

    integer k;

    localparam IDLE = 2'd0;
    localparam MAC  = 2'd1;
    localparam DONE = 2'd2;

    // =====================================================
    // FSM
    // =====================================================

    always @(posedge clk or posedge rst)
    begin
        if (rst)
        begin
            state   <= IDLE;
            done    <= 0;
            index   <= 0;
            out_bus <= 0;

            for (k = 0; k < OUT_SIZE; k = k + 1)
                acc[k] <= 0;
        end
        else
        begin
            case (state)

            // =============================
            // IDLE
            // =============================
            IDLE:
            begin
                done <= 0;

                if (start)
                begin
                    index <= 0;

                    for (k = 0; k < OUT_SIZE; k = k + 1)
                        acc[k] <= 0;

                    state <= MAC;
                end
            end

            // =============================
            // MAC accumulation
            // =============================
            MAC:
            begin
                for (k = 0; k < OUT_SIZE; k = k + 1)
                begin
                    acc[k] <= acc[k] +
                              in_mem[index] *
                              weight_mem[k*IN_SIZE + index];
                end

                if (index == IN_SIZE-1)
                    state <= DONE;
                else
                    index <= index + 1;
            end

            // =============================
            // DONE (scale Q7)
            // =============================
            DONE:
            begin
                for (k = 0; k < OUT_SIZE; k = k + 1)
                begin
                    // 🔥 Scale Q7 để match Python
                    out_bus[k*32 +: 32] <= acc[k] >>> 7;
                end

                done  <= 1;
                state <= IDLE;
            end

            endcase
        end
    end

endmodule