import numpy as np

IN_SIZE = 169
OUT_SIZE = 10

def load_hex_signed32(filename):
    data = []
    with open(filename) as f:
        for line in f:
            v = int(line.strip(), 16)
            if v >= (1 << 31):
                v -= (1 << 32)
            data.append(v)
    return np.array(data, dtype=np.int64)

# ===============================
# Load input
# ===============================
inp = load_hex_signed32("pool_feature.mem")

# ===============================
# Load weight_all (flattened)
# ===============================
weight_flat = load_hex_signed32("weight_all.mem")

# reshape lại thành (10,169)
weights = weight_flat.reshape(OUT_SIZE, IN_SIZE)

# ===============================
# Load bias
# ===============================
bias = load_hex_signed32("bias.mem")

# ===============================
# Golden FC
# ===============================
golden = np.zeros(OUT_SIZE, dtype=np.int64)

for k in range(OUT_SIZE):
    golden[k] = np.sum(inp * weights[k]) + bias[k]

# ===============================
# Load Verilog output
# ===============================
verilog = np.loadtxt("verilog_fc_out.txt")

print("\nChecking FC...")

if np.array_equal(golden, verilog):
    print("FC MATCH 100% ✅")
else:
    print("FC MISMATCH ❌")
    diff = np.where(golden != verilog)[0]
    print("First mismatch index:", diff[0])
    print("Python:", golden[diff[0]])
    print("Verilog:", verilog[diff[0]])
