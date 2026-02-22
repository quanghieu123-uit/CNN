import numpy as np

# =========================
# Load hex mem like $readmemh (signed int8)
# =========================
def load_mem_hex(path, max_n=None):
    data = []
    with open(path, "r") as f:
        for line in f:
            line = line.strip()
            if line == "":
                continue
            v = int(line, 16)
            if v >= 128:      # two's complement
                v -= 256
            data.append(v)
            if max_n is not None and len(data) >= max_n:
                break
    return np.array(data, dtype=np.int32)

# =========================
# Load image + kernel
# =========================
img = load_mem_hex("verilog_mem/image.mem", max_n=9)
ker = load_mem_hex("verilog_mem/img.mem",   max_n=9)

print("IMAGE (9 pixels):", img)
print("KERNEL (9 weights):", ker)

assert len(img) == 9, f"image.mem phải có ≥9 phần tử, hiện có {len(img)}"
assert len(ker) == 9, f"img.mem phải có ≥9 phần tử, hiện có {len(ker)}"

# =========================
# RAW MAC (giống conv3x3 của Verilog)
# =========================
raw = int(np.sum(img * ker))

# Q7 normalize
q7 = raw >> 7

# =========================
# Print result
# =========================
print("=================================")
print("PYTHON CONV_UNIT RAW =", raw)
print("PYTHON CONV_UNIT Q7  =", q7)
print("=================================")
