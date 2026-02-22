import torch
import torch.nn as nn
import torch.nn.functional as F
import torch.optim as optim
from torchvision import datasets, transforms

# =====================
# HW CNN MODEL (MATCH VERILOG)
# =====================
class HW_CNN(nn.Module):
    def __init__(self):
        super().__init__()

        self.conv1 = nn.Conv2d(
            in_channels=1,
            out_channels=3,
            kernel_size=3,
            stride=1,
            padding=0,
            bias=False
        )

        self.conv2 = nn.Conv2d(
            in_channels=3,
            out_channels=3,
            kernel_size=3,
            stride=1,
            padding=0,
            bias=False
        )

        self.fc1 = nn.Linear(3 * 5 * 5, 32, bias=False)
        self.fc2 = nn.Linear(32, 16, bias=False)
        self.fc3 = nn.Linear(16, 10, bias=False)

    def forward(self, x):
        # 28x28
        x = F.relu(self.conv1(x))      # 26x26
        x = F.max_pool2d(x, 2)         # 13x13

        x = F.relu(self.conv2(x))      # 11x11
        x = F.max_pool2d(x, 2)         # 5x5

        x = x.view(x.size(0), -1)      # 3*5*5 = 75

        x = self.fc1(x)
        x = self.fc2(x)
        x = self.fc3(x)

        return x


# =====================
# TRAIN / TEST FUNCTION
# =====================
def train(model, device, train_loader, optimizer, epoch):
    model.train()
    for batch_idx, (data, target) in enumerate(train_loader):
        data, target = data.to(device), target.to(device)

        optimizer.zero_grad()
        output = model(data)
        loss = F.cross_entropy(output, target)
        loss.backward()
        optimizer.step()

    print(f"Epoch {epoch}")


def test(model, device, test_loader):
    model.eval()
    correct = 0
    total = 0

    with torch.no_grad():
        for data, target in test_loader:
            data, target = data.to(device), target.to(device)
            output = model(data)
            pred = output.argmax(dim=1)
            correct += (pred == target).sum().item()
            total += target.size(0)

    acc = 100.0 * correct / total
    print(f"Test accuracy: {acc:.2f}%")
    return acc


# =====================
# MAIN
# =====================
def main():
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

    torch.manual_seed(0)

    transform = transforms.Compose([
        transforms.ToTensor(),
    ])

    train_loader = torch.utils.data.DataLoader(
        datasets.MNIST(
            root="./data",
            train=True,
            download=True,
            transform=transform
        ),
        batch_size=64,
        shuffle=True
    )

    test_loader = torch.utils.data.DataLoader(
        datasets.MNIST(
            root="./data",
            train=False,
            transform=transform
        ),
        batch_size=1000,
        shuffle=False
    )

    model = HW_CNN().to(device)

    optimizer = optim.Adam(model.parameters(), lr=0.001)

    for epoch in range(1, 6):
        train(model, device, train_loader, optimizer, epoch)
        test(model, device, test_loader)

    # SAVE WEIGHTS
    torch.save(model.state_dict(), "weights/hw_cnn.pth")
    print("[OK] Saved weights/hw_cnn.pth")


if __name__ == "__main__":
    main()
