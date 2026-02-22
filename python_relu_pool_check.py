import numpy as np

IMG_SIZE = 26

# ==========================
# ReLU Golden Model
# ==========================

print("Loading conv output...")

conv = np.loadtxt("verilog_feature_map.txt")

relu_python = np.maximum(conv, 0)

np.savetxt("python_relu_out.txt", relu_python, fmt="%d")

# So sánh với Verilog ReLU
verilog_relu = np.loadtxt("verilog_relu_out.txt")

print("\nChecking ReLU...")

if np.array_equal(relu_python[:len(verilog_relu)], verilog_relu):
    print("ReLU MATCH 100% ✅")
else:
    print("ReLU MISMATCH ❌")


# ==========================
# MaxPool Golden Model
# ==========================

print("\nRunning Python MaxPool...")

relu_map = relu_python.reshape(IMG_SIZE, IMG_SIZE)

pool_out = np.zeros((13,13), dtype=int)

for r in range(0, IMG_SIZE, 2):
    for c in range(0, IMG_SIZE, 2):

        block = relu_map[r:r+2, c:c+2]
        pool_out[r//2, c//2] = np.max(block)

pool_flat = pool_out.reshape(-1)

np.savetxt("python_pool_out.txt", pool_flat, fmt="%d")

# So sánh với Verilog
verilog_pool = np.loadtxt("verilog_pool_out.txt")

print("\nChecking MaxPool...")

if np.array_equal(pool_flat, verilog_pool):
    print("MaxPool MATCH 100% ✅")
else:
    print("MaxPool MISMATCH ❌")
    diff = np.where(pool_flat != verilog_pool)[0]
    print("First mismatch index:", diff[0])
    print("Python:", pool_flat[diff[0]])
    print("Verilog:", verilog_pool[diff[0]])
