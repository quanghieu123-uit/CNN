import torch
import random
import matplotlib.pyplot as plt
from torchvision import datasets, transforms
from hw_cnn_simple import HW_CNN_SIMPLE


# ==============================
# FLOAT -> Q7
# ==============================
def float_to_q7(tensor):
    tensor = tensor.clamp(-1, 1)
    tensor_q = (tensor * 128).round().to(torch.int8)
    return tensor_q


# ==============================
# EXPORT .MEM FILE
# ==============================
def export_mem(filename, tensor):
    with open(filename, "w") as f:
        for val in tensor.flatten():
            f.write(f"{int(val.item()) & 0xff:02x}\n")


# ==============================
# MAIN
# ==============================
def main():

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    # Load model
    model = HW_CNN_SIMPLE().to(device)
    model.load_state_dict(torch.load("weights/hw_cnn_simple.pth", map_location=device))
    model.eval()

    # MNIST
    transform = transforms.ToTensor()
    test_dataset = datasets.MNIST("./data", train=False, download=True, transform=transform)

    # 🔥 RANDOM IMAGE
    rand_index = random.randint(0, len(test_dataset)-1)
    img, label = test_dataset[rand_index]

    img_input = img.unsqueeze(0).to(device)

    # Python prediction
    with torch.no_grad():
        output = model(img_input)
        pred = output.argmax(dim=1).item()

    print("=====================================")
    print(f"Random index = {rand_index}")
    print(f"GT = {label}")
    print(f"PYTHON PRED = {pred}")
    print("=====================================")

    # ==============================
    # 🔥 HIỂN THỊ ẢNH GỐC
    # ==============================
    plt.figure(figsize=(4,4))
    plt.imshow(img.squeeze(), cmap="gray")
    plt.title(f"Index: {rand_index}\nGT = {label} | PRED = {pred}")
    plt.axis("off")
    plt.show()

    # Lưu ảnh gốc
    plt.imsave("verilog_mem/exported_image_original.png",
               img.squeeze(),
               cmap="gray")
    print("[OK] exported_image_original.png saved")

    # ==============================
    # 🔥 HIỂN THỊ ẢNH SAU QUANTIZE (Q7)
    # ==============================
    img_q7 = float_to_q7(img.squeeze())

    # Chuyển lại float để nhìn được
    img_q7_float = img_q7.float() / 128.0

    plt.figure(figsize=(4,4))
    plt.imshow(img_q7_float, cmap="gray")
    plt.title("Quantized Image (Q7)")
    plt.axis("off")
    plt.show()

    plt.imsave("verilog_mem/exported_image_q7.png",
               img_q7_float,
               cmap="gray")
    print("[OK] exported_image_q7.png saved")

    # ==============================
    # EXPORT IMAGE (Q7)
    # ==============================
    export_mem("verilog_mem/image.mem", img_q7)
    print("[OK] image.mem exported")

    # ==============================
    # EXPORT CONV WEIGHT
    # ==============================
    conv_w = float_to_q7(model.conv1.weight.detach().cpu())
    export_mem("verilog_mem/conv1_w.mem", conv_w)
    print("[OK] conv1_w.mem exported")

    # ==============================
    # EXPORT FC WEIGHT
    # ==============================
    fc_w = float_to_q7(model.fc1.weight.detach().cpu())
    export_mem("verilog_mem/fc1_w.mem", fc_w)
    print("[OK] fc1_w.mem exported")

    print("[DONE] Export complete.")


if __name__ == "__main__":
    main()