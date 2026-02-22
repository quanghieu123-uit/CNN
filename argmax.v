module argmax
#(
    parameter SIZE = 10
)
(
    input  wire clk,
    input  wire rst,
    input  wire start,
    input  wire signed [SIZE*32-1:0] in_bus,

    output reg  [3:0] predicted_class,
    output reg  signed [31:0] max_value,
    output reg  done
);

    integer i;

    reg signed [31:0] temp_max;
    reg [3:0] temp_index;
    reg signed [31:0] current_value;

    always @(posedge clk or posedge rst)
    begin
        if (rst) begin
            predicted_class <= 0;
            max_value       <= 0;
            done            <= 0;
        end
        else begin
            if (start && !done) begin

                temp_max   = in_bus[31:0];
                temp_index = 0;

                for (i = 1; i < SIZE; i = i + 1)
                begin
                    current_value = in_bus[i*32 +: 32];

                    if (current_value > temp_max) begin
                        temp_max   = current_value;
                        temp_index = i[3:0];
                    end
                end

                max_value       <= temp_max;
                predicted_class <= temp_index;
                done            <= 1;
            end
            else begin
                done <= 0;
            end
        end
    end

endmodule