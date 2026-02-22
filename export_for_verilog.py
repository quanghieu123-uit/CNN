import torch
import torch.nn as nn
import torch.nn.functional as F
from torchvision import datasets, transforms
import numpy as np
import os

# ============================================================
# 1. CNN MODEL – KHỚP VERILOG (HƯỚNG A)
# ============================================================
class HW_CNN(nn.Module):
    def __init__(self):
        super().__init__()

        # Conv 3x3 – KHÔNG bias (phù hợp hardware)
        self.conv1 = nn.Conv2d(1, 3, kernel_size=3, bias=False)
        self.conv2 = nn.Conv2d(3, 3, kernel_size=3, bias=False)

        # FC – KHÔNG bias
        self.fc1 = nn.Linear(3 * 5 * 5, 32, bias=False)
        self.fc2 = nn.Linear(32, 16, bias=False)
        self.fc3 = nn.Linear(16, 10, bias=False)

    def forward(self, x):
        x = F.relu(self.conv1(x))
        x = F.max_pool2d(x, 2)

        x = F.relu(self.conv2(x))
        x = F.max_pool2d(x, 2)

        x = x.view(x.size(0), -1)

        x = self.fc1(x)
        x = self.fc2(x)
        x = self.fc3(x)
        return x


# ============================================================
# 2. FIXED POINT Q7 (signed int8)
# ============================================================
SCALE = 128  # Q7.0

def float_to_q7(t):
    """
    float32 → int8 (Q7)
    clamp để tránh overflow
    """
    t = torch.clamp(t, -1.0, 0.9921875)  # 127/128
    return torch.round(t * SCALE).to(torch.int8)


# ============================================================
# 3. SAVE .mem FILE (HEX – 2's complement)
# ============================================================
def save_mem(path, data):
    with open(path, "w") as f:
        for v in data.flatten():
            v_int = int(v)          # ép sang Python int
            f.write(f"{v_int & 0xff:02x}\n")


# ============================================================
# 4. EXPORT LAYER (THEO ĐÚNG THỨ TỰ VERILOG)
# ============================================================
def export_layer(layer, name, folder="verilog_mem"):
    os.makedirs(folder, exist_ok=True)

    w_q7 = float_to_q7(layer.weight.detach().cpu())
    save_mem(f"{folder}/{name}_w.mem", w_q7)

    print(f"[OK] Exported {name} weight → {folder}/{name}_w.mem")


# ============================================================
# 5. EXPORT 1 ẢNH TEST (INPUT SRAM)
# ============================================================
def export_image(img, label, folder="verilog_mem"):
    os.makedirs(folder, exist_ok=True)

    img_q7 = float_to_q7(img)
    save_mem(f"{folder}/image.mem", img_q7)

    with open(f"{folder}/image_label.txt", "w") as f:
        f.write(str(label))

    print(f"[OK] Exported image, GT = {label}")


# ============================================================
# 6. MAIN
# ============================================================
def main():
    device = torch.device("cpu")

    transform = transforms.Compose([
        transforms.ToTensor(),
        transforms.Normalize((0.1307,), (0.3081,))
    ])

    test_loader = torch.utils.data.DataLoader(
        datasets.MNIST("./data", train=False, download=True, transform=transform),
        batch_size=1, shuffle=True
    )

    model = HW_CNN().to(device)
    model.eval()

    # ===== LOAD TRAINED WEIGHT (BẮT BUỘC) =====
    model.load_state_dict(
        torch.load("weights/hw_cnn.pth", map_location=device)
    )

    # ===== EXPORT WEIGHTS =====
    export_layer(model.conv1, "conv1")
    export_layer(model.conv2, "conv2")
    export_layer(model.fc1, "fc1")
    export_layer(model.fc2, "fc2")
    export_layer(model.fc3, "fc3")

    # ===== EXPORT 1 IMAGE =====
    img, label = next(iter(test_loader))
    export_image(img, label.item())

    # ===== PYTHON CHECK =====
    with torch.no_grad():
        out = model(img)
        pred = out.argmax(dim=1).item()

    print(f"[PYTHON CHECK] Predict = {pred}, GT = {label.item()}")


if __name__ == "__main__":
    main()
