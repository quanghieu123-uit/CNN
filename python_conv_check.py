import numpy as np

def load_mem_hex_signed(path):
    data = []
    with open(path) as f:
        for line in f:
            v = int(line.strip(), 16)
            if v >= 128:
                v -= 256
            data.append(v)
    return np.array(data, dtype=np.int8)


# ===== LOAD IMAGE =====
img = load_mem_hex_signed("verilog_mem/image.mem")
img = img.reshape(28, 28)

# ===== LOAD CONV1 WEIGHTS =====
w = load_mem_hex_signed("verilog_mem/conv1_w.mem")
w = w.reshape(3, 1, 3, 3)   # [out_ch, in_ch, k, k]

# ===== TEST: kernel 0, channel 0 =====
kernel = w[0, 0]

mac = 0
for i in range(3):
    for j in range(3):
        mac += int(img[i, j]) * int(kernel[i, j])

print("PYTHON CONV3x3 =", mac)
print("PYTHON CONV3x3 (Q7) =", mac >> 7)