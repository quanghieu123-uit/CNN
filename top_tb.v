`timescale 1ns / 1ps

module top_tb();

    // Parameters
    parameter CLK_PERIOD = 20;  // 50MHz
    parameter IMG_SIZE = 784;   // 28x28 = 784 pixels
    
    // Testbench signals
    reg clk;
    reg rst_n;
    reg [15:0] data_in;
    wire [3:0] decision;
    wire finish;
    
    // Internal signals for monitoring
    wire [31:0] cycle_count;
    reg [31:0] cycle_counter;
    
    // Memory arrays for loading data from files
    reg [15:0] weight_data [0:5069];      // FC weights (507 * 10)
    reg [15:0] image_data [0:783];        // Input image 28x28
    reg [15:0] conv_weights [0:26];       // 3 kernels * 3x3 = 27
    
    // Instantiate DUT (Device Under Test)
    // Assuming you have a top module that integrates all CNN components
    top_module DUT (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .decision(decision),
        .finish(finish)
        // Add other ports as needed
    );
    
    // Clock generation
    always begin
        #(CLK_PERIOD/2) clk = ~clk;
    end
    
    // Cycle counter
    always @(posedge clk) begin
        if (!rst_n)
            cycle_counter <= 0;
        else if (!finish)
            cycle_counter <= cycle_counter + 1;
    end
    
    // Main test sequence
    initial begin
        // Initialize signals
        clk = 0;
        rst_n = 0;
        data_in = 16'h0000;
        cycle_counter = 0;
        
        // Load test data from files
        load_fc_weights();
        load_test_image();
        load_conv_weights();
        
        // Apply reset
        #100;
        rst_n = 1;
        #100;
        
        $display("=== Starting LeNet-5 MNIST Recognition ===");
        $display("Time: %0t - System initialized", $time);
        
        // Wait for processing to complete
        wait(finish == 1'b1);
        
        // Display results
        $display("=== RESULT ===");
        $display("Time: %0d", $time);
        $display("Cycles: %0d", cycle_counter);
        $display("Predicted digit: %0d", decision);
        
        // Run for a bit more to observe
        #1000;
        
        $display("=== Simulation Completed ===");
        $finish;
    end
    
    // Task to load FC weights from file
    task load_fc_weights();
        integer i;
        begin
            $display("=== DEBUG: Loading FC Weights from file ===");
            
            // Load FC weights from file (5070 values)
            $readmemh("fc_weights.txt", weight_data);
            
            // Display first 10 values for verification
            $display("=== DEBUG: Loaded Weights (first 10 values) ===");
            $write("w[0]= %0d", weight_data[0]);
            for (i = 1; i < 10; i = i + 1) begin
                $write(", w[%0d]= %0d", i, weight_data[i]);
            end
            $display("");
            
            // Transfer weights to DUT
            transfer_fc_weights_to_dut();
        end
    endtask
    
    // Task to load test image from file
    task load_test_image();
        integer i;
        begin
            $display("=== DEBUG: Loading Image from file ===");
            
            // Load input image from file (784 pixels)
            $readmemh("input_image.txt", image_data);
            
            // Display first few pixel values for verification
            $display("Image loaded - First 10 pixels:");
            for (i = 0; i < 10; i = i + 1) begin
                $display("pixel[%0d] = %h", i, image_data[i]);
            end
            
            // Transfer image to DUT memory
            transfer_image_to_dut();
        end
    endtask
    
    // Task to load convolution weights from file
    task load_conv_weights();
        integer i;
        begin
            $display("=== DEBUG: Loading Convolution Weights from file ===");
            
            // Load convolution kernels from file (27 values)
            $readmemh("conv_weights.txt", conv_weights);
            
            // Display loaded conv weights for verification
            $display("Conv weights loaded - All 27 values:");
            for (i = 0; i < 27; i = i + 1) begin
                $write("%0d ", conv_weights[i]);
                if ((i + 1) % 9 == 0) $display(""); // New line every 9 values (3x3 kernel)
            end
            
            transfer_conv_weights_to_dut();
        end
    endtask
    
    // Task to transfer FC weights to DUT
    task transfer_fc_weights_to_dut();
        integer i;
        begin
            // Transfer to DUT memory arrays
            // Modify based on your actual DUT interface
            for (i = 0; i < 5070; i = i + 1) begin
                DUT.fc_weights[i] = weight_data[i];
            end
            $display("FC weights transferred to DUT memory");
        end
    endtask
    
    // Task to transfer image to DUT
    task transfer_image_to_dut();
        integer i;
        begin
            // Transfer input image to DUT memory
            for (i = 0; i < 784; i = i + 1) begin
                DUT.input_memory[i] = image_data[i];
            end
            $display("Image data transferred to DUT memory");
        end
    endtask
    
    // Task to transfer conv weights to DUT
    task transfer_conv_weights_to_dut();
        integer i;
        begin
            // Transfer convolution weights to DUT memory
            for (i = 0; i < 27; i = i + 1) begin
                DUT.conv_weights[i] = conv_weights[i];
            end
            $display("Convolution weights transferred to DUT memory");
        end
    endtask
    
    // Monitor key signals
    always @(posedge clk) begin
        if (finish) begin
            $display("Processing finished at time %0t", $time);
        end
    end
    
    // Timeout protection
    initial begin
        #20000000; // 20ms timeout
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule

// File formats expected:
// 1. input_image.txt: 784 hex values (28x28 pixels)
// 2. conv_weights.txt: 27 hex values (3 kernels * 3x3)
// 3. fc_weights.txt: 5070 hex values (507 inputs * 10 outputs)
