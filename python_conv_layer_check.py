import numpy as np
import os

IMG_W = 28
K = 3
OUT_W = 26

# =====================================================
# Load hex giống Verilog $readmemh (signed 8-bit)
# =====================================================
def load_mem_hex_signed8(path):
    data = []
    with open(path, "r") as f:
        for line in f:
            line = line.strip()
            if line == "":
                continue

            v = int(line, 16)

            # convert to signed 8-bit (two's complement)
            if v >= 128:
                v -= 256

            data.append(v)

    return np.array(data, dtype=np.int32)


print("Loading image.mem ...")
img_flat = load_mem_hex_signed8("verilog_mem/image.mem")
assert len(img_flat) == 784, f"image.mem phải có 784 phần tử, hiện có {len(img_flat)}"

print("Loading img.mem ...")
ker_source = load_mem_hex_signed8("verilog_mem/img.mem")
assert len(ker_source) >= 9, f"img.mem phải có ít nhất 9 phần tử"

# =====================================================
# Lấy 9 phần tử đầu làm kernel
# =====================================================
ker_flat = ker_source[:9]

img = img_flat.reshape(IMG_W, IMG_W)
ker = ker_flat.reshape(K, K)

print("\nKernel used:")
print(ker)

# =====================================================
# Convolution 3x3 (int32 giống Verilog)
# =====================================================
feature_map = np.zeros((OUT_W, OUT_W), dtype=np.int32)

for r in range(OUT_W):
    for c in range(OUT_W):
        window = img[r:r+3, c:c+3].astype(np.int32)
        k = ker.astype(np.int32)

        # ép int32 để tránh numpy dùng int64
        result = np.sum(window * k, dtype=np.int32)
        feature_map[r, c] = np.int32(result)

# =====================================================
# Save Python result
# =====================================================
flat_python = feature_map.reshape(-1)

np.savetxt("python_feature_map.txt",
           flat_python,
           fmt="%d")

print("\nPython feature map saved to python_feature_map.txt")

print("\nFirst 5 Python outputs:")
print(flat_python[:5])

# =====================================================
# Compare with Verilog output (if exists)
# =====================================================
if os.path.exists("verilog_feature_map.txt"):

    print("\nComparing with verilog_feature_map.txt ...")

    v = np.loadtxt("verilog_feature_map.txt", dtype=np.int32)

    if len(v) != len(flat_python):
        print("Length mismatch ❌")
        print("Verilog length:", len(v))
        print("Python length :", len(flat_python))

    elif np.array_equal(v, flat_python):
        print("MATCH 100% ✅")

    else:
        print("MISMATCH ❌")
        diff = np.where(v != flat_python)[0]
        idx = diff[0]

        print("\nFirst mismatch index:", idx)
        print("Verilog value :", int(v[idx]))
        print("Python  value :", int(flat_python[idx]))

        print("\nContext around mismatch:")
        start = max(0, idx-3)
        end = min(len(v), idx+3)

        print("Verilog:", v[start:end])
        print("Python :", flat_python[start:end])

else:
    print("\nNo verilog_feature_map.txt found.")
