# app.py
import os
import logging
import torch
import torch.nn as nn
from torchvision import transforms
from PIL import Image
import streamlit as st


# ===== Danh sách món ăn =====
classes = [
    "Banh beo", "Banh bot loc", "Banh can", "Banh canh", "Banh chung", "Banh cuon",
    "Banh duc", "Banh gio", "Banh khot", "Banh mi", "Banh pia", "Banh tet",
    "Banh trang nuong", "Banh xeo", "Bun bo Hue", "Bun dau mam tom", "Bun mam",
    "Bun rieu", "Bun thit nuong", "Ca kho to", "Canh chua", "Cao lau", "Chao long",
    "Com tam", "Goi cuon", "Hu tieu", "Mi quang", "Nem chua", "Pho", "Xoi xeo"
]

# ===== Định nghĩa ResNet18 custom  =====
class BasicBlock(nn.Module):
    def __init__(self, in_channels, out_channels, stride=1):
        super(BasicBlock, self).__init__()
        self.conv1 = nn.Conv2d(in_channels, out_channels, kernel_size=3, stride=stride, padding=1, bias=False)
        self.bn1 = nn.BatchNorm2d(out_channels)
        self.relu = nn.ReLU(inplace=True)
        self.conv2 = nn.Conv2d(out_channels, out_channels, kernel_size=3, stride=1, padding=1, bias=False)
        self.bn2 = nn.BatchNorm2d(out_channels)
        self.shortcut = nn.Sequential()
        if stride != 1 or in_channels != out_channels:
            self.shortcut = nn.Sequential(
                nn.Conv2d(in_channels, out_channels, kernel_size=1, stride=stride, bias=False),
                nn.BatchNorm2d(out_channels)
            )
    def forward(self, x):
        out = self.conv1(x); out = self.bn1(out); out = self.relu(out)
        out = self.conv2(out); out = self.bn2(out)
        out += self.shortcut(x); out = self.relu(out)
        return out

class ResNet18(nn.Module):
    def __init__(self, num_classes=30):
        super(ResNet18, self).__init__()
        self.in_channels = 64
        self.conv1 = nn.Conv2d(3, 64, kernel_size=3, stride=1, padding=1, bias=False)
        self.bn1 = nn.BatchNorm2d(64); self.relu = nn.ReLU(inplace=True)
        self.maxpool = nn.MaxPool2d(kernel_size=3, stride=2, padding=1)
        self.layer1 = self._make_layer(BasicBlock, 64, 2, stride=1)
        self.layer2 = self._make_layer(BasicBlock, 128, 2, stride=2)
        self.layer3 = self._make_layer(BasicBlock, 256, 2, stride=2)
        self.layer4 = self._make_layer(BasicBlock, 512, 2, stride=2)
        self.avgpool = nn.AdaptiveAvgPool2d((1, 1))
        self.fc = nn.Linear(512, num_classes)
    def _make_layer(self, block, out_channels, num_blocks, stride):
        strides = [stride] + [1] * (num_blocks - 1)
        layers = []
        for stride in strides:
            layers.append(block(self.in_channels, out_channels, stride))
            self.in_channels = out_channels
        return nn.Sequential(*layers)
    def forward(self, x):
        out = self.conv1(x); out = self.bn1(out); out = self.relu(out); out = self.maxpool(out)
        out = self.layer1(out); out = self.layer2(out); out = self.layer3(out); out = self.layer4(out)
        out = self.avgpool(out); out = out.view(out.size(0), -1); out = self.fc(out)
        return out

# ===== Load model (cache) =====
@st.cache_resource
def load_model(model_path="model_2.pth"):
    try:
        model = ResNet18(num_classes=len(classes))
        if not os.path.exists(model_path):
            st.error(f"Model file not found: {model_path}")
            return None
        state = torch.load(model_path, map_location="cpu")
        model.load_state_dict(state)
        model.eval()
        return model
    except Exception as e:
        logging.exception("Failed to load model")
        st.error(f"Failed to load model: {e}")
        return None

model = load_model()

# ===== Transform (dùng cho inference) =====
transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406],
                         [0.229, 0.224, 0.225])
])

def predict_image(image: Image.Image):
    if model is None:
        return "Unknown", 0.0
    try:
        img_t = transform(image).unsqueeze(0)  # shape [1,3,224,224]
        with torch.no_grad():
            outputs = model(img_t)
            probs = torch.nn.functional.softmax(outputs, dim=1)[0]
            pred_idx = int(torch.argmax(probs).item())
            prob = float(probs[pred_idx].item())
        return classes[pred_idx], prob
    except Exception as e:
        logging.exception("Prediction failed")
        st.error(f"Prediction failed: {e}")
        return "Unknown", 0.0

# ===== Streamlit UI (webcam capture) =====
st.title("🎥 Nhận diện món ăn Việt Nam (Webcam)")
st.write("Nhấn 'Take photo' để chụp 1 frame từ webcam và nhận diện món ăn.")

camera_image = st.camera_input("Bật webcam nhận diện")

if camera_image is not None:
    image = Image.open(camera_image).convert("RGB")
    # --> sửa use_column_width thành use_container_width
    st.image(image, caption="Ảnh từ webcam", use_container_width=True)

    label, confidence = predict_image(image)
    st.success(f"👉 Món ăn dự đoán: **{label}**  —  Độ tin cậy: {confidence:.2f}")
