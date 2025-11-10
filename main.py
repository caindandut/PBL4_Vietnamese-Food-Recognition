# main.py (Phiên bản đã sửa lỗi cú pháp và thêm Giai đoạn 2)

import uvicorn
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import mysql.connector
import torch
from torchvision import transforms
from PIL import Image
import io
import cv2
from fastapi.responses import StreamingResponse
import subprocess
import time
import numpy as np

# ... (Import cho Giai đoạn 2)
from pydantic import BaseModel
from typing import Optional
from passlib.context import CryptContext
from jose import JWTError, jwt
from datetime import datetime, timedelta, timezone
from fastapi import Depends
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm

# ======== CÀI ĐẶT CƠ BẢN ========
app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
) # <-- LỖI CÚ PHÁP CỦA BẠN ĐÃ ĐƯỢC SỬA (DẤU NGOẶC ĐÓNG ĐÃ ĐƯỢC CHUYỂN LÊN ĐÂY)

# ======== CÀI ĐẶT BẢO MẬT & JWT (Giai đoạn 2) ========
# (Khối code này giờ đã nằm đúng vị trí)

# THAY ĐỔI CHUỖI NÀY thành một chuỗi ngẫu nhiên của riêng bạn
SECRET_KEY = "day-la-khoa-bi-mat-rat-manh-cua-toi-hay-thay-doi-no" 
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60 * 24 * 7 # Token hết hạn sau 7 ngày

# Cài đặt mã hóa mật khẩu
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Cài đặt để đọc token từ Header "Authorization: Bearer <token>"
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="login")

# Pydantic models (định nghĩa cấu trúc dữ liệu)
class UserCreate(BaseModel):
    username: str
    password: str

class Token(BaseModel): # <-- Model MỚI cho phản hồi
    access_token: str
    token_type: str

class TokenData(BaseModel):
    username: Optional[str] = None

# ======== CÁC HÀM TIỆN ÍCH BẢO MẬT (Giai đoạn 2) ========
def verify_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)

def hash_password(password):
    return pwd_context.hash(password)

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None):
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.now(timezone.utc) + expires_delta
    else:
        expire = datetime.now(timezone.utc) + timedelta(minutes=15) 
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

async def get_current_user_optional(token: str = Depends(oauth2_scheme)):
    """
    Hàm này cố gắng lấy user, nhưng không báo lỗi nếu không có.
    Nó trả về username (nếu đăng nhập) hoặc None (nếu là khách).
    """
    if token is None:
        return None # Khách
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        username: str = payload.get("sub")
        if username is None:
            return None # Token lỗi
        return username
    except JWTError:
        return None # Token hết hạn hoặc sai

async def get_current_user_required(token: str = Depends(oauth2_scheme)):
    """
    Hàm này "bảo vệ" API.
    Nó YÊU CẦU user phải đăng nhập, nếu không sẽ báo lỗi 401.
    """
    user = await get_current_user_optional(token)
    if user is None:
        raise HTTPException(
            status_code=401,
            detail="Yêu cầu đăng nhập để thực hiện hành động này",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user

# ======== API XÁC THỰC (Giai đoạn 2) ========
@app.post("/register")
async def register(user: UserCreate):
    """API để tạo tài khoản mới"""
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Không thể kết nối database")
    cursor = conn.cursor(dictionary=True)
    
    cursor.execute("SELECT * FROM users WHERE username = %s", (user.username,))
    if cursor.fetchone():
        cursor.close()
        conn.close()
        raise HTTPException(status_code=400, detail="Tên đăng nhập đã tồn tại")
        
    hashed_pass = hash_password(user.password)
    
    try:
        cursor.execute("INSERT INTO users (username, hashed_password) VALUES (%s, %s)", (user.username, hashed_pass))
        conn.commit()
    except mysql.connector.Error as err:
        print(f"Lỗi khi đăng ký: {err}")
        raise HTTPException(status_code=500, detail="Lỗi server khi tạo tài khoản")
    finally:
        cursor.close()
        conn.close()
        
    return {"message": "Tạo tài khoản thành công"}

@app.post("/login", response_model=Token)
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    """
    API để đăng nhập (ĐÃ THAY ĐỔI LỚN).
    Sử dụng form data thay vì JSON.
    Trả về token trong một JSON response.
    """
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Không thể kết nối database")
    cursor = conn.cursor(dictionary=True)
    
    cursor.execute("SELECT * FROM users WHERE username = %s", (form_data.username,))
    user_db = cursor.fetchone()
    cursor.close()
    conn.close()
    
    if not user_db or not verify_password(form_data.password, user_db['hashed_password']):
        raise HTTPException(status_code=401, detail="Sai tên đăng nhập hoặc mật khẩu")
        
    access_token_expires = timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": user_db['username']}, expires_delta=access_token_expires
    )
    
    # Trả token về cho frontend
    return {"access_token": access_token, "token_type": "bearer"}

@app.get("/me")
async def read_users_me(current_user: str = Depends(get_current_user_required)):
    """
    API để kiểm tra xem ai đang đăng nhập.
    API này bây giờ được bảo vệ, chỉ ai có token hợp lệ mới gọi được.
    """
    return {"username": current_user}

# ======== API LỊCH SỬ (MỚI - Giai đoạn 3) ========
@app.get("/history")
async def get_history(current_user: str = Depends(get_current_user_required)):
    """
    API được bảo vệ. Chỉ user đã đăng nhập mới xem được.
    Lấy lịch sử nhận diện của chính user đó.
    """
    conn = get_db_connection()
    if not conn:
         raise HTTPException(status_code=500, detail="Khong the ket noi den database")
    
    cursor = conn.cursor(dictionary=True)
    try:
        # Truy vấn kết hợp 3 bảng: users, history, dishes
        query = """
            SELECT h.id as history_id, d.id as dish_id, d.name, d.description, d.image_url, d.class_id, h.recognized_at
            FROM history h
            JOIN users u ON h.user_id = u.id
            JOIN dishes d ON h.dish_id = d.id
            WHERE u.username = %s
            ORDER BY h.recognized_at DESC
            LIMIT 20
        """
        cursor.execute(query, (current_user,))
        history_results = cursor.fetchall()
        
        # Lấy thêm nguyên liệu và hướng dẫn cho từng món ăn
        for item in history_results:
            dish_id = item['dish_id']
            
            # Lấy nguyên liệu
            query_ingredients = "SELECT i.name, di.quantity FROM dish_ingredients di JOIN ingredients i ON di.ingredient_id = i.id WHERE di.dish_id = %s"
            cursor.execute(query_ingredients, (dish_id,))
            item['ingredients'] = cursor.fetchall()
            
            # Lấy hướng dẫn
            query_instructions = "SELECT step_number, description, image_url FROM instructions WHERE dish_id = %s ORDER BY step_number ASC"
            cursor.execute(query_instructions, (dish_id,))
            item['instructions'] = cursor.fetchall()
        
        return history_results
    except Exception as e:
         print(f"Loi truy van lich su: {e}")
         raise HTTPException(status_code=500, detail="Loi truy van lich su.")
    finally:
         if cursor: cursor.close()
         if conn: conn.close()

class SaveHistoryRequest(BaseModel):
    dish_id: int

@app.post("/save_history")
async def save_history(request: SaveHistoryRequest, current_user: str = Depends(get_current_user_required)):
    """
    API để lưu món ăn vào lịch sử khi user nhấn nút lưu
    """
    conn = get_db_connection()
    if not conn:
        raise HTTPException(status_code=500, detail="Khong the ket noi den database")
    
    cursor = conn.cursor(dictionary=True)
    try:
        # Lấy user_id từ username
        cursor.execute("SELECT id FROM users WHERE username = %s", (current_user,))
        user_db = cursor.fetchone()
        if not user_db:
            raise HTTPException(status_code=404, detail="Khong tim thay user")
        
        user_id = user_db['id']
        
        # Lưu vào bảng history
        cursor.execute("INSERT INTO history (user_id, dish_id) VALUES (%s, %s)", (user_id, request.dish_id))
        conn.commit()
        
        return {"message": "Da luu vao lich su thanh cong"}
    except Exception as e:
        conn.rollback()
        print(f"LOI: Khong the luu lich su: {e}")
        raise HTTPException(status_code=500, detail="Khong the luu lich su")
    finally:
        if cursor: cursor.close()
        if conn: conn.close()

# ======== KẾT NỐI DATABASE ========
db_config = {
    'host': 'localhost',
    'user': 'root',
    'password': 'Ledangkhanh@2005',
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
model = torch.jit.load("model_traced.pt", map_location="cpu")
model.eval()
print("Da tai xong model PyTorch!")

# ======== XỬ LÝ ẢNH ========
transform = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406], [0.229, 0.224, 0.225])
])

# ======== CÀI ĐẶT BỘ LỌC CHẤT LƯỢNG ========
BLUR_THRESHOLD = 100.0 
CONFIDENCE_THRESHOLD = 0.7 

# ======== HÀM KIỂM TRA ẢNH MỜ (MỚI) ========
def is_image_blurry(image_bytes: bytes, threshold: float = BLUR_THRESHOLD):
    try:
        data = np.frombuffer(image_bytes, dtype=np.uint8)
        image = cv2.imdecode(data, cv2.IMREAD_COLOR)
        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
        variance = cv2.Laplacian(gray, cv2.CV_64F).var()
        print(f"DEBUG: Do mo cua anh (Laplacian Variance) = {variance}")
        return variance < threshold
    except Exception as e:
        print(f"Loi khi kiem tra do mo: {e}")
        return False

# ======== HÀM DỰ ĐOÁN (ĐÃ CẬP NHẬT) ========
def predict_pytorch(image_bytes: bytes):
    try:
        if is_image_blurry(image_bytes):
            return -3 # Mã lỗi: Ảnh mờ
        
        image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        img_t = transform(image).unsqueeze(0)
        with torch.no_grad():
            outputs = model(img_t)
            probs = torch.nn.functional.softmax(outputs, dim=1)
            confidence, predicted_idx = torch.max(probs, 1)
            class_id = predicted_idx.item()
            confidence_score = confidence.item()
            print(f"DEBUG: Model du doan class_id = {class_id} voi do tin cay {confidence_score:.2f}")
            if confidence_score < CONFIDENCE_THRESHOLD:
                return -2 # Mã lỗi: Độ tin cậy thấp
        return class_id
    except Exception as e:
        print(f"Loi trong qua trinh du doan: {e}")
        return -1 # Mã lỗi: Lỗi xử lý chung

# Hàm tái sử dụng để truy vấn DB
def get_food_details(class_id, cursor):
    cursor.execute("SELECT * FROM dishes WHERE class_id = %s", (class_id,))
    dish = cursor.fetchone()
    if not dish:
        raise HTTPException(status_code=404, detail=f"Khong tim thay mon an voi class_id = {class_id}")
    dish_id = dish['id']
    query_ingredients = "SELECT i.name, di.quantity FROM dish_ingredients di JOIN ingredients i ON di.ingredient_id = i.id WHERE di.dish_id = %s"
    cursor.execute(query_ingredients, (dish_id,))
    ingredients = cursor.fetchall()
    query_instructions = "SELECT step_number, description, image_url FROM instructions WHERE dish_id = %s ORDER BY step_number ASC"
    cursor.execute(query_instructions, (dish_id,))
    instructions = cursor.fetchall()
    return { "dish": dish, "ingredients": ingredients, "instructions": instructions }

# ======== API: NHẬN DIỆN TỪ FILE UPLOAD (ĐÃ CẬP NHẬT) ========
@app.post("/predict")
async def predict(file: UploadFile = File(...), current_user: Optional[str] = Depends(get_current_user_optional)):
    image_bytes = await file.read()
    class_id = predict_pytorch(image_bytes)

    if class_id == -1:
         raise HTTPException(status_code=500, detail="Loi xu ly anh hoac du doan.")
    if class_id == -2 or class_id == -3:
         if class_id == -2: print("LỖI: Độ tin cậy thấp (< 0.5)")
         if class_id == -3: print(f"LỖI: Ảnh quá mờ (Variance < {BLUR_THRESHOLD})")
         raise HTTPException(status_code=400, detail="Nhận diện thất bại. Vui lòng chụp ảnh lại.")

    conn = get_db_connection()
    if not conn:
         raise HTTPException(status_code=500, detail="Khong the ket noi den database")
    
    cursor = conn.cursor(dictionary=True)
    try:
        # 1. Lấy thông tin món ăn (tách ra từ hàm cũ)
        cursor.execute("SELECT * FROM dishes WHERE class_id = %s", (class_id,))
        dish_details = cursor.fetchone()
        if not dish_details:
            raise HTTPException(status_code=404, detail=f"Khong tim thay mon an voi class_id = {class_id}")
        
        dish_id = dish_details['id']

        # 2. Lấy nguyên liệu
        query_ingredients = "SELECT i.name, di.quantity FROM dish_ingredients di JOIN ingredients i ON di.ingredient_id = i.id WHERE di.dish_id = %s"
        cursor.execute(query_ingredients, (dish_id,))
        ingredients = cursor.fetchall()
        
        # 3. Lấy hướng dẫn
        query_instructions = "SELECT step_number, description, image_url FROM instructions WHERE dish_id = %s ORDER BY step_number ASC"
        cursor.execute(query_instructions, (dish_id,))
        instructions = cursor.fetchall()
        
        # 4. Trả về kết quả (KHÔNG TỰ ĐỘNG LƯU LỊCH SỬ)
        return { "dish": dish_details, "ingredients": ingredients, "instructions": instructions }

    except HTTPException as e:
         raise e
    except Exception as e:
         print(f"Loi truy van database: {e}")
         raise HTTPException(status_code=500, detail="Loi truy van database.")
    finally:
         if cursor: cursor.close()
         if conn: conn.close()

# ======== STREAM VIDEO (Giữ nguyên) ========
def run_v4l2_cmd(cmd_args):
    try:
        res = subprocess.run(["v4l2-ctl"] + cmd_args, capture_output=True, text=True, check=False)
        return res.stdout + res.stderr
    except FileNotFoundError:
        return "v4l2-ctl not found (install v4l-utils)"

def adjust_gamma(image, gamma=1.0):
    invGamma = 1.0 / gamma
    table = np.array([((i / 255.0) ** invGamma) * 255 for i in np.arange(256)]).astype("uint8")
    return cv2.LUT(image, table)

def get_video_stream():
    """Generator trả về multipart JPEG frames."""
    # ... (code hàm get_video_stream của bạn giữ nguyên) ...
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=white_balance_automatic=0"])
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=white_balance_temperature=4500"])
    # ... (các lệnh v4l2-ctl khác)
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=auto_exposure=1"])
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=exposure_time_absolute=150"])
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=gain=16"])
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=sharpness=8"])
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=contrast=40"])
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=saturation=60"])
    run_v4l2_cmd(["-d", "/dev/video0", "--set-ctrl=gamma=105"])

    cap = cv2.VideoCapture(0, cv2.CAP_V4L2)
    cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
    cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)
    cap.set(cv2.CAP_PROP_FPS, 10)
    jpeg_quality = [int(cv2.IMWRITE_JPEG_QUALITY), 90]

    if not cap.isOpened():
        print("Lỗi: Không thể mở webcam.")
        return
    # ... (phần còn lại của hàm giữ nguyên) ...
    for _ in range(10):
        cap.read()
        time.sleep(0.03)
    print("Bắt đầu stream video (improved settings)...")

    try:
        while True:
            ret, frame = cap.read()
            if not ret:
                print("Lỗi: Không thể đọc frame. Dừng stream.")
                break
            
            # ... (hậu xử lý đã comment out) ...

            (flag, encodedImage) = cv2.imencode(".jpg", frame, jpeg_quality)
            if not flag:
                continue

            yield (b'--frame\r\n'
                   b'Content-Type: image/jpeg\r\n\r\n' +
                   bytearray(encodedImage) + b'\r\n')
    except Exception as e:
        print(f"Stream bị lỗi hoặc client ngắt kết nối: {e}")
    finally:
        cap.release()
        print("Dừng stream, giải phóng webcam.")


# Endpoint stream
@app.get("/video_feed")
async def video_feed():
    print("Yeu cau stream video...")
    headers = {"Access-Control-Allow-Origin": "*"}
    return StreamingResponse(get_video_stream(),
                             media_type="multipart/x-mixed-replace; boundary=frame",
                             headers=headers)

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)