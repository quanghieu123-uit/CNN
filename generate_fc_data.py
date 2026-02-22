import numpy as np

IN_SIZE = 169
OUT_SIZE = 10

np.random.seed(1)

# sinh số nhỏ để tránh overflow lớn
inp = np.random.randint(-50, 50, IN_SIZE, dtype=np.int32)
weights = np.random.randint(-5, 5, (OUT_SIZE, IN_SIZE), dtype=np.int32)
bias = np.random.randint(-20, 20, OUT_SIZE, dtype=np.int32)

def save_mem(filename, data):
    with open(filename, "w") as f:
        for val in data:
            val = int(val)  # ⚠ ép sang Python int trước

            if val < 0:
                val = (1 << 32) + val  # two's complement 32-bit

            f.write("{:08x}\n".format(val))

# Save input
save_mem("pool_feature.mem", inp)

# Flatten weight thành 1D
save_mem("weight_all.mem", weights.reshape(-1))

# Save bias
save_mem("bias.mem", bias)

print("FC test data generated successfully.")
