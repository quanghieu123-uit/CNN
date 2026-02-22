import torch
import torch.nn as nn
import torch.nn.functional as F


class HW_CNN_SIMPLE(nn.Module):

    def __init__(self):
        super().__init__()

        # 1 input channel → 1 output channel
        self.conv1 = nn.Conv2d(
            in_channels=1,
            out_channels=1,
            kernel_size=3,
            stride=1,
            padding=0,
            bias=False
        )

        # 13x13 = 169
        self.fc1 = nn.Linear(
            13 * 13,
            10,
            bias=False
        )

    def forward(self, x):

        # 28x28
        x = self.conv1(x)      # 26x26
        x = F.relu(x)
        x = F.max_pool2d(x, 2) # 13x13

        x = x.view(x.size(0), -1)  # 169

        x = self.fc1(x)

        return x