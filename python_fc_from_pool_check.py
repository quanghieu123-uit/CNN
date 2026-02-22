import torch
import numpy as np
from export_for_verilog import HW_CNN

device = "cpu"

# Load trained model
model = HW_CNN().to(device)
model.load_state_dict(torch.load("weights/hw_cnn.pth", map_location=device))
model.eval()

# Load pool output từ Verilog
pool = np.loadtxt("verilog_pool_out.txt", dtype=np.int32)
pool = torch.tensor(pool, dtype=torch.float32)

# reshape về 1x75 (vì 3*5*5 nếu đúng CNN)
# nếu bạn đang test layer 1 thì sửa lại cho đúng kích thước
pool = pool.view(1, -1)

with torch.no_grad():
    out = model.fc1(pool)
    out = model.fc2(out)
    out = model.fc3(out)

pred = out.argmax(dim=1).item()
print("PYTHON FINAL PRED =", pred)