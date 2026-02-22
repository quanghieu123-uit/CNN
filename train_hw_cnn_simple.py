import torch
import torch.optim as optim
import torch.nn.functional as F
import matplotlib.pyplot as plt
from torchvision import datasets, transforms
from hw_cnn_simple import HW_CNN_SIMPLE


# ==============================
# TRAIN
# ==============================
def train(model, device, train_loader, optimizer, epoch):

    model.train()
    total_loss = 0

    for batch_idx, (data, target) in enumerate(train_loader):

        data, target = data.to(device), target.to(device)

        optimizer.zero_grad()

        output = model(data)

        loss = F.cross_entropy(output, target)

        loss.backward()
        optimizer.step()

        total_loss += loss.item()

        # 🔥 Hiển thị 1 ảnh ở epoch đầu tiên
        if batch_idx == 0:
            img = data[0].cpu().squeeze()
            gt = target[0].item()
            pred = output.argmax(dim=1)[0].item()

            plt.figure(figsize=(3,3))
            plt.imshow(img, cmap="gray")
            plt.title(f"Epoch {epoch}\nGT = {gt} | PRED = {pred}")
            plt.axis("off")
            plt.show()

    avg_loss = total_loss / len(train_loader)
    print(f"Epoch {epoch} - Train Loss: {avg_loss:.4f}")


# ==============================
# TEST
# ==============================
def test(model, device, test_loader):

    model.eval()
    correct = 0
    total = 0

    with torch.no_grad():
        for batch_idx, (data, target) in enumerate(test_loader):

            data, target = data.to(device), target.to(device)

            output = model(data)
            pred = output.argmax(dim=1)

            correct += (pred == target).sum().item()
            total += target.size(0)

            # 🔥 Hiển thị 6 ảnh batch đầu
            if batch_idx == 0:
                images = data[:6].cpu()
                labels = target[:6]
                preds = pred[:6]

                plt.figure(figsize=(10, 4))
                for i in range(6):
                    plt.subplot(1, 6, i+1)
                    plt.imshow(images[i].squeeze(), cmap="gray")
                    plt.title(f"{labels[i].item()}/{preds[i].item()}")
                    plt.axis("off")
                plt.show()

    acc = 100.0 * correct / total
    print(f"Test accuracy: {acc:.2f}%")
    return acc


# ==============================
# MAIN
# ==============================
def main():

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    torch.manual_seed(0)

    # ⚠ KHÔNG normalize (để khớp hardware Q7)
    transform = transforms.ToTensor()

    train_loader = torch.utils.data.DataLoader(
        datasets.MNIST("./data", train=True, download=True, transform=transform),
        batch_size=64,
        shuffle=True
    )

    test_loader = torch.utils.data.DataLoader(
        datasets.MNIST("./data", train=False, transform=transform),
        batch_size=1000,
        shuffle=False
    )

    model = HW_CNN_SIMPLE().to(device)

    optimizer = optim.Adam(model.parameters(), lr=0.001)

    acc_history = []

    for epoch in range(1, 6):
        train(model, device, train_loader, optimizer, epoch)
        acc = test(model, device, test_loader)
        acc_history.append(acc)

    # 🔥 Plot accuracy
    plt.figure()
    plt.plot(range(1, 6), acc_history)
    plt.xlabel("Epoch")
    plt.ylabel("Accuracy (%)")
    plt.title("Test Accuracy per Epoch")
    plt.grid()
    plt.show()

    torch.save(model.state_dict(), "weights/hw_cnn_simple.pth")
    print("[OK] Saved weights/hw_cnn_simple.pth")


if __name__ == "__main__":
    main()