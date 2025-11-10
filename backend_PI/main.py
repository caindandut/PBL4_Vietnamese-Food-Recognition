# main.py (Phiên bản cuối cùng, có stream video)

import uvicorn
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import mysql.connector
import torch
from torchvision import transforms
from PIL import Image
import io
import cv2
from fastapi.responses import StreamingResponse # <-- Thư viện cho stream

# ======== CÀI ĐẶT CƠ BẢN ========
app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # Cho phép tất cả cho dễ test
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ======== KẾT NỐI DATABASE ========
db_config = {
    'host': 'localhost',
    'user': 'root', # Đã sửa thành root
    'password': 'Ledangkhanh@2005', # Mật khẩu root bạn đã đặt
    'database': 'vnfood'
}
def get_db_connection():
    try:
        conn = mysql.connector.connect(**db_config)
        return conn
    except mysql.connector.Error as err:
        print(f"Loi ket noi database: {err}")
        return None

# ======== TẢI MODEL PYTORCH ========
print("Dang tai model PyTorch...")
# Đảm bảo bạn đang dùng file .pth và file kiến trúc, hoặc file .pt đã trace
# Cách dùng .pth:
# from model_architecture import ResNet18
# model = ResNet18(num_classes=30)
# model.load_state_dict(torch.load("model_2.pth", map_location="cpu"))
# Cách dùng .pt đã trace (đơn giản hơn):
model = torch.jit.load("model_traced.pt", map_location="cpu")
model.eval()
print("Da tai xong model PyTorch!")

# ======== XỬ LÝ ẢNH ========
transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225])
])

# ======== HÀM DỰ ĐOÁN ========
def predict_pytorch(image_bytes: bytes):
    try:
        image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        img_t = transform(image).unsqueeze(0)
        with torch.no_grad():
            outputs = model(img_t)
            _, predicted_idx = torch.max(outputs, 1)
            class_id = predicted_idx.item()
        return class_id
    except Exception as e:
        print(f"Loi trong qua trinh du doan: {e}")
        # Trả về -1 hoặc giá trị đặc biệt nếu dự đoán lỗi, thay vì crash server
        return -1 # Hoặc raise HTTPException tùy bạn muốn xử lý lỗi thế nào

# Hàm tái sử dụng để truy vấn DB
def get_food_details(class_id, cursor):
    cursor.execute("SELECT * FROM dishes WHERE class_id = %s", (class_id,))
    dish = cursor.fetchone()
    if not dish:
        # Nếu không tìm thấy món ăn, có thể trả về lỗi hoặc thông báo "Không xác định"
        raise HTTPException(status_code=404, detail=f"Khong tim thay mon an voi class_id = {class_id}")
    dish_id = dish['id']
    query_ingredients = "SELECT i.name, di.quantity FROM dish_ingredients di JOIN ingredients i ON di.ingredient_id = i.id WHERE di.dish_id = %s"
    cursor.execute(query_ingredients, (dish_id,))
    ingredients = cursor.fetchall()
    query_instructions = "SELECT step_number, description, image_url FROM instructions WHERE dish_id = %s ORDER BY step_number ASC"
    cursor.execute(query_instructions, (dish_id,))
    instructions = cursor.fetchall()
    return { "dish": dish, "ingredients": ingredients, "instructions": instructions }

# ======== API: NHẬN DIỆN TỪ FILE UPLOAD (Dùng cho cả ảnh chụp từ stream) ========
@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    image_bytes = await file.read()
    class_id = predict_pytorch(image_bytes)

    # Xử lý trường hợp dự đoán lỗi
    if class_id == -1:
         raise HTTPException(status_code=500, detail="Loi xu ly anh hoac du doan.")

    print(f"DEBUG: Model du doan ra class_id = {class_id}") # In ra class_id

    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Khong the ket noi den database")
    
    cursor = conn.cursor(dictionary=True)
    try:
        return get_food_details(class_id, cursor)
    except HTTPException as e: # Bắt lỗi 404 nếu không tìm thấy món ăn
        raise e
    except Exception as e: # Bắt các lỗi database khác
         print(f"Loi truy van database: {e}")
         raise HTTPException(status_code=500, detail="Loi truy van database.")
    finally:
        if cursor: cursor.close()
        if conn: conn.close()

# --- PHẦN STREAM VIDEO ---
# --- PHẦN STREAM VIDEO (ĐÃ SỬA LỖI) ---
def get_video_stream():
    """Hàm tạo video stream, liên tục đọc frame từ webcam."""
    cap = cv2.VideoCapture(0)
    
    # Thêm cài đặt webcam
    cap.set(cv2.CAP_PROP_BRIGHTNESS, 150) 
    
    if not cap.isOpened():
        print("Lỗi: Không thể mở webcam.")
        return

    print("Bắt đầu stream video...")
    
    # Thêm try...finally để đảm bảo server không sập
    try:
        while True:
            ret, frame = cap.read()
            if not ret:
                print("Lỗi: Không thể đọc frame. Dừng stream.")
                break
            
            (flag, encodedImage) = cv2.imencode(".jpg", frame)
            if not flag:
                continue
                
            # Gửi frame đi
            yield(b'--frame\r\n' b'Content-Type: image/jpeg\r\n\r\n' + 
                  bytearray(encodedImage) + b'\r\n')
    
    except Exception as e:
        # Ghi lại lỗi khi client ngắt kết nối hoặc có lỗi bất ngờ
        print(f"Stream bị lỗi hoặc client ngắt kết nối: {e}")
        
    finally:
        # Dòng này RẤT QUAN TRỌNG:
        # Luôn giải phóng webcam dù có lỗi gì xảy ra
        print("Dừng stream video, giải phóng webcam.")
        cap.release()
# ---------------------------------------

@app.get("/video_feed")
async def video_feed():
    """API endpoint để cung cấp video stream."""
    print("Yeu cau stream video...")
    return StreamingResponse(get_video_stream(),
                             media_type="multipart/x-mixed-replace; boundary=frame",
                             headers={"Access-Control-Allow-Origin": "*",
                                     "Access-Control-Allow-Methods": "GET",
                                     "Access-Control-Allow-Headers": "*"})
# -----------------------------

# API này không còn cần thiết nếu frontend tự chụp và gửi ảnh đến /predict
# Bạn có thể xóa hoặc giữ lại để tham khảo
# @app.post("/capture_and_predict")
# async def capture_and_predict():
#     # ... code cũ ...

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)