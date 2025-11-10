# convert_pytorch_model.py

import torch
from model_architecture import ResNet18  # <-- Thay đổi quan trọng: Import kiến trúc từ file mới

# 1. Tải kiến trúc model và nạp trọng số từ file .pth
print("Khởi tạo kiến trúc model...")
model = ResNet18(num_classes=25)  # <-- Thay đổi quan trọng: Sử dụng class ResNet18 của bạn

print("Tải trọng số từ file model_22.pth...")
# map_location='cpu' rất quan trọng để đảm bảo model chạy trên CPU
model.load_state_dict(torch.load('model_22.pth', map_location=torch.device('cpu')))
model.eval()
print("Đã tải model PyTorch thành công!")

# 2. Chuyển đổi model sang định dạng "traced" của PyTorch Script
print("Bắt đầu trace model...")
example_input = torch.rand(1, 3, 224, 224) # Đầu vào giả để trace
traced_model = torch.jit.trace(model, example_input)
print("Đã trace model thành công!")

# 3. Lưu model đã được trace ra file .pt (chúng ta sẽ không dùng quantization nữa cho đơn giản)
# File này sẽ được dùng trên Raspberry Pi
traced_model.save("model_traced.pt")
print("Đã lưu model đã trace thành công ra file 'model_traced.pt'")