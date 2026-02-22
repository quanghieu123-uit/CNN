import numpy as np
import os

# ===============================
# CONFIG
# ===============================
IMG_FILE = "img.mem"
WEIGHT_DIR = "weights"

# ===============================
# LOAD FUNCTIONS
# ===============================

def load_txt_signed(path):
    data = []
    with open(path, "r") as f:
        for line in f:
            line = line.strip()
            if line == "":
                continue
            data.append(int(line))
    return np.array(data, dtype=np.int32)


def load_weight(name):
    return load_txt_signed(os.path.join(WEIGHT_DIR, name))


# ===============================
# BASIC LAYERS
# ===============================

def relu(x):
    return np.maximum(0, x)


def conv2d_single(in_map, kernel, bias, stride=2):
    h, w = in_map.shape
    k = kernel.shape[0]
    out_h = (h - k) // stride + 1
    out_w = (w - k) // stride + 1

    out = np.zeros((out_h, out_w), dtype=np.int32)

    for i in range(out_h):
        for j in range(out_w):
            region = in_map[i*stride:i*stride+k, j*stride:j*stride+k]
            out[i, j] = np.sum(region * kernel) + bias

    return relu(out)


def conv_layer(x, weight_raw, bias_raw, in_ch, out_ch, k=5):
    weight = weight_raw.reshape(out_ch, in_ch, k, k)
    bias = bias_raw

    outputs = []

    for oc in range(out_ch):
        acc = None
        for ic in range(in_ch):
            conv = conv2d_single(x[ic], weight[oc, ic], 0)
            if acc is None:
                acc = conv
            else:
                acc += conv
        acc += bias[oc]
        outputs.append(relu(acc))

    return np.array(outputs)


def flatten(x):
    return x.reshape(-1)


def fully_connected(x, weight_raw, bias):
    out_size = len(bias)
    in_size = len(x)

    weight = weight_raw.reshape(out_size, in_size)
    return np.dot(weight, x) + bias


# ===============================
# MAIN
# ===============================

if __name__ == "__main__":

    print("===== PYTHON CNN GOLDEN MODEL (CLEAN) =====")

    # ---------- LOAD IMAGE ----------
    if not os.path.exists(IMG_FILE):
        print("ERROR: img.mem not found!")
        print("Put img.mem in same folder as python_cnn_check.py")
        exit()

    img = load_txt_signed(IMG_FILE)
    img = img.reshape(1, 28, 28)
    print("Image:", img.shape)

    # ---------- LOAD WEIGHTS ----------
    conv1_w = load_weight("conv1_weight.txt")
    conv1_b = load_weight("conv1_bias.txt")

    conv2_w = load_weight("conv2_weight.txt")
    conv2_b = load_weight("conv2_bias.txt")

    fc1_w = load_weight("fc1_weight.txt")
    fc1_b = load_weight("fc1_bias.txt")

    fc2_w = load_weight("fc2_weight.txt")
    fc2_b = load_weight("fc2_bias.txt")

    fc3_w = load_weight("fc3_weight.txt")
    fc3_b = load_weight("fc3_bias.txt")

    # ---------- CONV1 ----------
    x = conv_layer(img, conv1_w, conv1_b, in_ch=1, out_ch=3, k=5)
    print("Conv1:", x.shape)

    # ---------- CONV2 ----------
    x = conv_layer(x, conv2_w, conv2_b, in_ch=3, out_ch=3, k=5)
    print("Conv2:", x.shape)

    # ---------- FLATTEN ----------
    x = flatten(x)
    print("Flatten:", len(x))

    # ---------- FC1 ----------
    x = fully_connected(x, fc1_w, fc1_b)
    x = relu(x)
    print("FC1:", len(x))

    # ---------- FC2 ----------
    x = fully_connected(x, fc2_w, fc2_b)
    x = relu(x)
    print("FC2:", len(x))

    # ---------- FC3 ----------
    x = fully_connected(x, fc3_w, fc3_b)
    print("FC3:", len(x))

    # ---------- SOFTMAX ----------
    exp = np.exp(x - np.max(x))
    prob = exp / np.sum(exp)

    pred = np.argmax(prob)

    print("Prediction:", pred)
    print("Probabilities:", prob)
