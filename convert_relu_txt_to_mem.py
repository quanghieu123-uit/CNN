import numpy as np

# Load decimal output từ Verilog
data = np.loadtxt("verilog_relu_out.txt", dtype=int)

with open("relu_feature_map.mem", "w") as f:
    for val in data:
        # convert sang hex 32-bit
        if val < 0:
            val = (1 << 32) + val  # two's complement

        f.write("{:08x}\n".format(val))

print("relu_feature_map.mem created successfully!")
