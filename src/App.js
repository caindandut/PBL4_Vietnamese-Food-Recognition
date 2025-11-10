// src/App.js (Phiên bản Giai đoạn 4 - Đã sửa lỗi ESLint)

import React, { useState, useRef, useEffect, useCallback } from 'react';
import axios from 'axios';
import 'bootstrap/dist/css/bootstrap.min.css';
import { 
  Container, Row, Col, Card, Button, Form, Spinner, Alert, 
  ListGroup, Image, Tabs, Tab, Nav, Navbar, Dropdown, Modal 
} from 'react-bootstrap';

// Import React Toastify
import { ToastContainer, toast } from 'react-toastify';
import 'react-toastify/dist/ReactToastify.css';

// Translations
const translations = {
  vi: {
    appName: 'Nhận diện Món ăn',
    login: 'Đăng nhập',
    register: 'Đăng ký',
    logout: 'Đăng xuất',
    hello: 'Chào',
    uploadImage: 'Tải ảnh lên',
    recognize: 'Nhận diện',
    history: 'Lịch sử',
    systemTitle: 'Hệ Thống Nhận Diện Món Ăn Việt Nam',
    systemSubtitle: 'Công nghệ AI nhận diện món ăn thông minh',
    chooseFile: 'Chọn ảnh từ thiết bị của bạn',
    preview: 'Ảnh xem trước:',
    recognizeFromFile: 'Nhận diện từ File',
    recognizing: 'Đang nhận diện...',
    capture: 'Chụp ảnh',
    recapture: 'Chụp lại',
    recognizeThis: 'Nhận diện ảnh này',
    processing: 'Đang xử lý, vui lòng chờ...',
    saveToHistory: 'Lưu vào lịch sử',
    loginToSave: 'Đăng nhập để lưu',
    ingredients: 'Nguyên liệu cần chuẩn bị',
    steps: 'Các bước thực hiện',
    step: 'Bước',
    loginTitle: 'Đăng nhập',
    registerTitle: 'Đăng ký tài khoản',
    username: 'Tên đăng nhập',
    password: 'Mật khẩu',
    back: 'Quay lại',
    noAccount: 'Chưa có tài khoản?',
    registerNow: 'Đăng ký ngay',
    haveAccount: 'Đã có tài khoản?',
    loginSuccess: 'Đăng nhập thành công!',
    logoutSuccess: 'Bạn đã đăng xuất.',
    registerSuccess: 'Tạo tài khoản thành công',
    pleaseLogin: 'Vui lòng đăng nhập để xem lịch sử nhận diện.',
    noHistory: 'Bạn chưa có lịch sử nhận diện nào.',
    recognizedAt: 'Nhận diện lúc:',
    pleaseLoginToSave: 'Vui lòng đăng nhập để lưu lịch sử!',
    nothingToSave: 'Không có gì để lưu!',
    autoSaved: 'đã được lưu tự động!',
    autoSavedToHistory: 'Đã tự động lưu vào lịch sử!',
    language: 'Ngôn ngữ',
    selectFile: 'Chọn tệp',
    noFileSelected: 'Không có tệp nào được chọn',
    vietnamese: 'Tiếng Việt',
    english: 'English'
  },
  en: {
    appName: 'Food Recognition',
    login: 'Login',
    register: 'Register',
    logout: 'Logout',
    hello: 'Hello',
    uploadImage: 'Upload Image',
    recognize: 'Recognize',
    history: 'History',
    systemTitle: 'Vietnamese Food Recognition System',
    systemSubtitle: 'AI-powered smart food recognition technology',
    chooseFile: 'Choose image from your device',
    preview: 'Preview:',
    recognizeFromFile: 'Recognize from File',
    recognizing: 'Recognizing...',
    capture: 'Capture',
    recapture: 'Recapture',
    recognizeThis: 'Recognize this image',
    processing: 'Processing, please wait...',
    saveToHistory: 'Save to History',
    loginToSave: 'Login to Save',
    ingredients: 'Ingredients needed',
    steps: 'Cooking Steps',
    step: 'Step',
    loginTitle: 'Login',
    registerTitle: 'Register Account',
    username: 'Username',
    password: 'Password',
    back: 'Back',
    noAccount: "Don't have an account?",
    registerNow: 'Register now',
    haveAccount: 'Already have an account?',
    loginSuccess: 'Login successful!',
    logoutSuccess: 'You have logged out.',
    registerSuccess: 'Account created successfully',
    pleaseLogin: 'Please login to view recognition history.',
    noHistory: 'You have no recognition history yet.',
    recognizedAt: 'Recognized at:',
    pleaseLoginToSave: 'Please login to save history!',
    nothingToSave: 'Nothing to save!',
    autoSaved: 'has been automatically saved!',
    autoSavedToHistory: 'Automatically saved to history!',
    language: 'Language',
    selectFile: 'Choose File',
    noFileSelected: 'No file chosen',
    vietnamese: 'Tiếng Việt',
    english: 'English'
  }
};

function App() {
  // --- State chính của ứng dụng ---
  const [selectedFile, setSelectedFile] = useState(null);
  const [dishData, setDishData] = useState(null); // Kết quả nhận diện
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [activeTab, setActiveTab] = useState('upload');
  
  // --- State cho Webcam ---
  const [capturedImageBlob, setCapturedImageBlob] = useState(null); 
  const [capturedImagePreview, setCapturedImagePreview] = useState(null); 
  const videoStreamRef = useRef(null); 
  const canvasRef = useRef(null);
  const fileInputRef = useRef(null); 
  
  // --- State mới cho Giai đoạn 2 & 3 ---
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [currentUser, setCurrentUser] = useState(null);
  const [currentView, setCurrentView] = useState('main'); // 'main', 'login', 'register'
  const [history, setHistory] = useState([]); // State lưu lịch sử
  const [selectedHistoryItem, setSelectedHistoryItem] = useState(null); // Món ăn được chọn để hiển thị trong modal
  const [showHistoryModal, setShowHistoryModal] = useState(false); // Hiển thị modal chi tiết món ăn
  const [darkMode, setDarkMode] = useState(() => {
    const saved = localStorage.getItem('darkMode');
    return saved ? JSON.parse(saved) : false;
  });
  const [language, setLanguage] = useState(() => {
    const saved = localStorage.getItem('language');
    return saved || 'vi';
  });
  // const [showHistory, setShowHistory] = useState(false); // <-- ĐÃ XÓA (Lỗi 1 & 2)

  // Translation function
  const t = (key) => {
    return translations[language][key] || key;
  };

  // --- State cho form Đăng nhập/Đăng ký ---
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');

  // --- Cấu hình API ---
  const PI_ADDRESS = "192.168.1.10"; // <-- Thay đổi IP nếu cần
  const API_URL = `http://${PI_ADDRESS}:8000`;

  // Tạo một "instance" của axios để tự động đính kèm token
  const api = useCallback(() => {
    const token = localStorage.getItem('token');
    return axios.create({
      baseURL: API_URL,
      headers: {
        'Authorization': `Bearer ${token}`
      }
    });
  }, [API_URL]); // <-- ĐÃ SỬA (Lỗi 3)

  // --- Logic Xác thực (Giai đoạn 2) ---

  // Kiểm tra đăng nhập khi tải trang
  useEffect(() => {
    const checkLoginStatus = async () => {
      const token = localStorage.getItem('token');
      if (token) {
        try {
          const response = await api().get('/me'); // Gọi /me với token
          setCurrentUser(response.data.username);
          setIsLoggedIn(true);
        } catch (e) {
          localStorage.removeItem('token');
          setIsLoggedIn(false);
        }
      }
    };
    checkLoginStatus();
  }, [api]); // Thêm 'api' vào dependency array của useEffect

  // Áp dụng dark mode
  useEffect(() => {
    localStorage.setItem('darkMode', JSON.stringify(darkMode));
    if (darkMode) {
      document.documentElement.setAttribute('data-bs-theme', 'dark');
      document.body.classList.add('bg-dark', 'text-light');
    } else {
      document.documentElement.setAttribute('data-bs-theme', 'light');
      document.body.classList.remove('bg-dark', 'text-light');
    }
  }, [darkMode]);

  const toggleDarkMode = () => {
    setDarkMode(!darkMode);
  };

  const toggleLanguage = () => {
    const newLang = language === 'vi' ? 'en' : 'vi';
    setLanguage(newLang);
    localStorage.setItem('language', newLang);
  };

  const handleRegister = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const response = await axios.post(`${API_URL}/register`, { username, password });
      toast.success(t('registerSuccess') + (language === 'vi' ? ". Vui lòng đăng nhập." : ". Please login."));
      setCurrentView('login'); 
    } catch (err) {
      const errorMsg = err.response?.data?.detail || (language === 'vi' ? 'Đăng ký thất bại.' : 'Registration failed.');
      toast.error(errorMsg);
    } finally {
      setLoading(false);
    }
  };

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const formData = new FormData();
      formData.append('username', username);
      formData.append('password', password);

      const response = await axios.post(`${API_URL}/login`, formData);
      
      const token = response.data.access_token;
      localStorage.setItem('token', token); 
      
      setCurrentUser(username);
      setIsLoggedIn(true);
      setCurrentView('main');
      toast.success(t('loginSuccess'));
    } catch (err) {
      const errorMsg = err.response?.data?.detail || (language === 'vi' ? 'Đăng nhập thất bại.' : 'Login failed.');
      toast.error(errorMsg);
    } finally {
      setLoading(false);
    }
  };

  const handleLogout = () => {
    localStorage.removeItem('token');
    setIsLoggedIn(false);
    setCurrentUser(null);
    setHistory([]);
    // Reset về tab upload nếu đang ở tab history
    if (activeTab === 'history') {
      setActiveTab('upload');
    }
    toast.info(t('logoutSuccess'));
  };

  // --- Logic Lịch sử (Giai đoạn 3) ---

  const fetchHistory = async () => {
    if (isLoggedIn) {
      setLoading(true);
      try {
        const response = await api().get('/history');
        console.log('History data from API:', response.data);
        // Kiểm tra từng item có ingredients và instructions không
        response.data.forEach((item, idx) => {
          console.log(`Item ${idx}:`, {
            name: item.name,
            hasIngredients: Array.isArray(item.ingredients),
            ingredientsLength: item.ingredients?.length,
            hasInstructions: Array.isArray(item.instructions),
            instructionsLength: item.instructions?.length
          });
        });
        setHistory(response.data);
      } catch (err) {
        toast.error(language === 'vi' ? "Không thể tải lịch sử." : "Unable to load history.");
      } finally {
        setLoading(false);
      }
    }
  };
  
  // Hàm xử lý khi nhấn nút "Lưu vào lịch sử"
  const handleSaveToHistory = async () => {
    if (!dishData) {
      toast.error(t('nothingToSave'));
      return;
    }

    if (!isLoggedIn) {
      toast.warn(t('pleaseLoginToSave'));
      setCurrentView('login'); 
      return;
    }
    
    setLoading(true);
    try {
      // Gọi API để lưu vào lịch sử
      const response = await api().post('/save_history', {
        dish_id: dishData.dish.id
      }, {
        headers: {
          'Content-Type': 'application/json'
        }
      });
      toast.success(`"${dishData.dish.name}" ${t('autoSaved')}`);
      // Refresh lịch sử nếu đang ở tab history
      if (activeTab === 'history') {
        fetchHistory();
      }
    } catch (err) {
      const errorMsg = err.response?.data?.detail || (language === 'vi' ? 'Không thể lưu vào lịch sử.' : 'Unable to save to history.');
      toast.error(errorMsg);
    } finally {
      setLoading(false);
    }
  };


  // --- Logic Nhận diện & Chụp ảnh (Không đổi) ---

  const handleFileChange = (event) => {
    const file = event.target.files[0];
    if (file) {
      setSelectedFile(file);
      const previewUrl = URL.createObjectURL(file);
      setCapturedImagePreview(previewUrl); 
      setCapturedImageBlob(file); 
      setDishData(null); 
      setError('');
    }
  };

  const sendImageToPredictAPI = async (imageBlob) => {
    if (!imageBlob) {
        setError(language === 'vi' ? 'Không có ảnh để nhận diện!' : 'No image to recognize!');
        return;
    }
    setLoading(true);
    setError('');
    setDishData(null);
    const formData = new FormData();
    formData.append('file', imageBlob, "capture.jpg");

    try {
      const response = await api().post(`/predict`, formData, { 
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      setDishData(response.data);
    } catch (err) {
      const errorMsg = err.response?.data?.detail || (language === 'vi' ? 'Nhận diện thất bại! Vui lòng thử lại.' : 'Recognition failed! Please try again.');
      setError(errorMsg);
    } finally {
      setLoading(false);
    }
  };

  const handleUpload = () => {
    sendImageToPredictAPI(selectedFile);
  };
  
  const handleCaptureFrame = () => {
    if (videoStreamRef.current && canvasRef.current) {
      const videoElement = videoStreamRef.current; 
      const canvas = canvasRef.current;
      canvas.width = videoElement.naturalWidth || videoElement.width || 640;
      canvas.height = videoElement.naturalHeight || videoElement.height || 480;
      try {
        const context = canvas.getContext('2d');
        context.drawImage(videoElement, 0, 0, canvas.width, canvas.height);
        canvas.toBlob((blob) => {
          if (blob) {
            setCapturedImageBlob(blob);
            if (capturedImagePreview) {
              URL.revokeObjectURL(capturedImagePreview);
            }
            setCapturedImagePreview(URL.createObjectURL(blob));
            setDishData(null);
            setError('');
          } else {
            setError("Không thể tạo ảnh Blob từ canvas.");
          }
        }, 'image/jpeg', 0.9);
      } catch (e) {
         console.error("Lỗi khi vẽ ảnh lên canvas (Tainted Canvas?):", e);
         setError("Lỗi khi chụp ảnh từ stream. Đảm bảo backend đã gửi header CORS.");
      }
    } else {
      setError("Không thể truy cập stream video để chụp.");
    }
  };

  const handleRecognizeCaptured = () => {
    sendImageToPredictAPI(capturedImageBlob);
  };

  // Hàm render kết quả
  const renderResults = () => {
     if (loading) {
      return (
        <div className="text-center mt-4">
          <Spinner animation="border" variant="primary" />
          <p>{t('processing')}</p>
        </div>
      );
    }
    if (error) {
        return <Alert variant="danger" className="mt-3">{error}</Alert>;
    }
    if (!dishData) return null;

    return (
      <Card className={`mt-4 ${darkMode ? 'bg-dark text-light border-secondary' : ''}`}>
        <Card.Header as="h3" className={darkMode ? 'bg-dark text-light border-secondary' : ''}>{dishData.dish.name}</Card.Header>
        {/* Nút lưu lịch sử (hiển thị khi có kết quả) */}
        {isLoggedIn && (
           <Button variant="outline-primary" size="sm" onClick={handleSaveToHistory} className="m-2">
             🔖 {t('saveToHistory')}
           </Button>
        )}
        {!isLoggedIn && (
           <Button variant="outline-secondary" size="sm" onClick={() => { setCurrentView('login'); toast.warn(t('pleaseLoginToSave')); }} className="m-2">
             🔖 {t('loginToSave')}
           </Button>
        )}

        <Card.Img variant="top" src={dishData.dish.image_url || 'https://via.placeholder.com/600x300.png?text=Ảnh+món+ăn'} alt={dishData.dish.name}/>
        <Card.Body>
          <Card.Text>{dishData.dish.description}</Card.Text>
          <hr className={darkMode ? 'border-secondary' : ''}/>
          <h4>{t('ingredients')}</h4>
          <ListGroup variant="flush" className={darkMode ? 'bg-dark' : ''}>
            {dishData.ingredients.map((item, index) => (
              <ListGroup.Item key={`ingredient-${dishData.dish.id}-${index}-${item.name}`} className={darkMode ? 'bg-dark text-light border-secondary' : ''}>
                <strong>{item.name}:</strong> {item.quantity}
              </ListGroup.Item>
            ))}
          </ListGroup>
          <hr className={darkMode ? 'border-secondary' : ''}/>
          <h4>{t('steps')}</h4>
          {dishData.instructions.map((step, index) => (
             <div key={`step-${dishData.dish.id}-${step.step_number}-${index}`} className="mb-4">
                <h5>{t('step')} {step.step_number}</h5>
                <p>{step.description}</p>
                {step.image_url && <Image src={step.image_url} rounded fluid alt={`Ảnh minh họa bước ${step.step_number}`} />}
             </div>
          ))}
        </Card.Body>
      </Card>
    );
  };
  
  // Hàm render tab Lịch sử
  const renderHistoryTab = () => {
    if (!isLoggedIn) {
      return (
        <Card.Body>
          <p>{t('pleaseLogin')}</p>
          <Button variant="primary" onClick={() => setCurrentView('login')}>{t('login')}</Button>
        </Card.Body>
      );
    }
    
    return (
      <Card.Body>
        {loading && <Spinner animation="border" />}
        {!loading && history.length === 0 && <p>{t('noHistory')}</p>}
        <ListGroup variant="flush" className={darkMode ? 'bg-dark' : ''}>
          {history.map((item) => (
            <ListGroup.Item 
              key={item.history_id} 
              className={`d-flex align-items-center ${darkMode ? 'bg-dark text-light border-secondary' : ''}`}
              style={{ cursor: 'pointer' }}
              onClick={() => {
                console.log('Selected item:', item); // Debug
                setSelectedHistoryItem(item);
                setShowHistoryModal(true);
              }}
            >
              <Image 
                src={item.image_url} 
                thumbnail 
                style={{ width: '80px', height: '80px', objectFit: 'cover' }} 
                className="me-3" 
              />
              <div className="flex-grow-1">
                <h5 className="mb-1">{item.name}</h5>
                <small className={darkMode ? 'text-light' : 'text-muted'} style={{ opacity: darkMode ? 0.8 : 1 }}>
                  {t('recognizedAt')} {new Date(item.recognized_at).toLocaleString()}
                </small>
              </div>
              <span style={{ fontSize: '1.2rem', color: darkMode ? '#ccc' : '#666' }}>▶</span>
            </ListGroup.Item>
          ))}
        </ListGroup>
      </Card.Body>
    );
  };

  return (
    <>
      <ToastContainer autoClose={3000} hideProgressBar />

      {/* Thanh Navbar mới cho Đăng nhập/Đăng xuất */}
      <Navbar 
        expand="lg" 
        style={{ 
          background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
          boxShadow: '0 2px 10px rgba(0,0,0,0.1)',
          padding: '0.75rem 0'
        }}
        variant="dark"
      >
        <Container>
          <Navbar.Brand 
            href="#" 
            onClick={(e) => { e.preventDefault(); setCurrentView('main'); }}
            style={{ 
              fontWeight: '700', 
              fontSize: '1.5rem',
              letterSpacing: '0.5px',
              display: 'flex',
              alignItems: 'center',
              gap: '10px',
              cursor: 'pointer'
            }}
          >
            <span style={{ fontSize: '1.8rem' }}>🍜</span>
            {t('appName')}
          </Navbar.Brand>
          <Navbar.Toggle aria-controls="basic-navbar-nav" />
          <Navbar.Collapse id="basic-navbar-nav" className="justify-content-end">
            <Nav className="align-items-center">
              <Dropdown className="me-2">
                <Dropdown.Toggle
                  variant="outline-light"
                  style={{
                    border: '1px solid rgba(255,255,255,0.3)',
                    borderRadius: '6px',
                    padding: '0.4rem 0.8rem',
                    backgroundColor: 'rgba(255,255,255,0.1)',
                    transition: 'all 0.3s ease',
                    fontSize: '0.9rem',
                    fontWeight: '500'
                  }}
                  onMouseEnter={(e) => {
                    e.target.style.backgroundColor = 'rgba(255,255,255,0.2)';
                  }}
                  onMouseLeave={(e) => {
                    e.target.style.backgroundColor = 'rgba(255,255,255,0.1)';
                  }}
                >
                  {language === 'vi' ? '🇻🇳' : ''} {language === 'vi' ? t('vietnamese') : t('english')}
                </Dropdown.Toggle>
                <Dropdown.Menu 
                  style={{
                    backgroundColor: darkMode ? '#212529' : '#fff',
                    border: darkMode ? '1px solid #495057' : '1px solid #dee2e6'
                  }}
                >
                  <Dropdown.Item
                    onClick={() => {
                      if (language !== 'vi') {
                        setLanguage('vi');
                        localStorage.setItem('language', 'vi');
                      }
                    }}
                    active={language === 'vi'}
                    style={{
                      backgroundColor: language === 'vi' ? (darkMode ? '#495057' : '#e9ecef') : 'transparent',
                      color: darkMode ? '#fff' : '#212529'
                    }}
                  >
                    🇻🇳 {t('vietnamese')}
                  </Dropdown.Item>
                  <Dropdown.Item
                    onClick={() => {
                      if (language !== 'en') {
                        setLanguage('en');
                        localStorage.setItem('language', 'en');
                      }
                    }}
                    active={language === 'en'}
                    style={{
                      backgroundColor: language === 'en' ? (darkMode ? '#495057' : '#e9ecef') : 'transparent',
                      color: darkMode ? '#fff' : '#212529'
                    }}
                  >
                    {t('english')}
                  </Dropdown.Item>
                </Dropdown.Menu>
              </Dropdown>
              <Button
                variant="outline-light"
                onClick={toggleDarkMode}
                style={{
                  border: '1px solid rgba(255,255,255,0.3)',
                  borderRadius: '6px',
                  padding: '0.4rem 0.8rem',
                  marginRight: '1rem',
                  backgroundColor: 'rgba(255,255,255,0.1)',
                  transition: 'all 0.3s ease'
                }}
                onMouseEnter={(e) => {
                  e.target.style.backgroundColor = 'rgba(255,255,255,0.2)';
                }}
                onMouseLeave={(e) => {
                  e.target.style.backgroundColor = 'rgba(255,255,255,0.1)';
                }}
              >
                {darkMode ? '☀️' : '🌙'}
              </Button>
              {isLoggedIn ? (
                <>
                  <div
                    style={{ 
                      color: 'rgba(255,255,255,0.95)',
                      fontWeight: '500',
                      paddingRight: '1rem',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '8px',
                      fontSize: '0.95rem'
                    }}
                  >
                    <span style={{ fontSize: '1.2rem' }}>👤</span>
                    {t('hello')}, <strong style={{ fontWeight: '600' }}>{currentUser}</strong>!
                  </div>
                  <Nav.Link 
                    onClick={handleLogout}
                    style={{
                      color: 'rgba(255,255,255,0.9)',
                      fontWeight: '500',
                      padding: '0.5rem 1rem',
                      borderRadius: '6px',
                      transition: 'all 0.3s ease',
                      backgroundColor: 'rgba(255,255,255,0.1)',
                      marginLeft: '0.5rem'
                    }}
                    onMouseEnter={(e) => {
                      e.target.style.backgroundColor = 'rgba(255,255,255,0.2)';
                      e.target.style.color = '#fff';
                    }}
                    onMouseLeave={(e) => {
                      e.target.style.backgroundColor = 'rgba(255,255,255,0.1)';
                      e.target.style.color = 'rgba(255,255,255,0.9)';
                    }}
                  >
                    {t('logout')}
                  </Nav.Link>
                </>
              ) : (
                <>
                  <Nav.Link 
                    onClick={() => { setUsername(''); setPassword(''); setCurrentView('login'); }}
                    style={{
                      color: 'rgba(255,255,255,0.9)',
                      fontWeight: '500',
                      padding: '0.5rem 1rem',
                      borderRadius: '6px',
                      transition: 'all 0.3s ease',
                      marginRight: '0.5rem'
                    }}
                    onMouseEnter={(e) => {
                      e.target.style.backgroundColor = 'rgba(255,255,255,0.15)';
                      e.target.style.color = '#fff';
                    }}
                    onMouseLeave={(e) => {
                      e.target.style.backgroundColor = 'transparent';
                      e.target.style.color = 'rgba(255,255,255,0.9)';
                    }}
                  >
                    {t('login')}
                  </Nav.Link>
                  <Nav.Link 
                    onClick={() => { setUsername(''); setPassword(''); setCurrentView('register'); }}
                    style={{
                      color: '#fff',
                      fontWeight: '600',
                      padding: '0.5rem 1.5rem',
                      borderRadius: '6px',
                      transition: 'all 0.3s ease',
                      backgroundColor: 'rgba(255,255,255,0.2)',
                      border: '1px solid rgba(255,255,255,0.3)'
                    }}
                    onMouseEnter={(e) => {
                      e.target.style.backgroundColor = 'rgba(255,255,255,0.3)';
                      e.target.style.transform = 'translateY(-1px)';
                    }}
                    onMouseLeave={(e) => {
                      e.target.style.backgroundColor = 'rgba(255,255,255,0.2)';
                      e.target.style.transform = 'translateY(0)';
                    }}
                  >
                    {t('register')}
                  </Nav.Link>
                </>
              )}
            </Nav>
          </Navbar.Collapse>
        </Container>
      </Navbar>

      {/* Nội dung ứng dụng */}
      <Container className="my-5">
        <Row className="justify-content-center">
          {currentView === 'main' && (
          <Col md={8}>
              <>
                <Card className={`shadow-sm ${darkMode ? 'bg-dark text-light border-secondary' : ''}`} style={{ border: 'none', borderRadius: '12px', overflow: 'hidden' }}>
                  <Card.Header 
                    style={{ 
                      background: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
                      color: '#fff',
                      padding: '2rem 1.5rem',
                      border: 'none'
                    }}
                    className="text-center"
                  >
                    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '15px', marginBottom: '0.5rem' }}>
                      <span style={{ fontSize: '2.5rem' }}>🍜</span>
                      <h2 
                        style={{ 
                          margin: 0, 
                          fontWeight: '700', 
                          fontSize: '2rem',
                          letterSpacing: '0.5px',
                          textShadow: '0 2px 4px rgba(0,0,0,0.1)'
                        }}
                      >
                        {t('systemTitle')}
                      </h2>
                    </div>
                    <p style={{ margin: 0, opacity: 0.95, fontSize: '1rem', fontWeight: '300' }}>
                      {t('systemSubtitle')}
                    </p>
                  </Card.Header>
                  <Tabs
                    activeKey={activeTab}
                    onSelect={(k) => {
                        setActiveTab(k);
                        setCapturedImageBlob(null);
                        if (capturedImagePreview) URL.revokeObjectURL(capturedImagePreview);
                        setCapturedImagePreview(null);
                        setSelectedFile(null);
                        setError('');
                        setDishData(null);
                        
                        if (k === 'history') {
                          fetchHistory();
                        }
                    }}
                    className="mb-0"
                    justify
                    style={{ borderBottom: '1px solid #e0e0e0' }}
                  >
                    <Tab eventKey="upload" title={`📤 ${t('uploadImage')}`}>
                      <Card.Body style={{ padding: '2rem' }}>
                        <Form.Group controlId="formFile" className="mb-3">
                          <Form.Label style={{ fontWeight: '500', marginBottom: '0.75rem', color: darkMode ? '#ccc' : '#555' }}>
                            {t('chooseFile')}
                          </Form.Label>
                          <div style={{ position: 'relative' }}>
                            <input
                              ref={fileInputRef}
                              type="file"
                              onChange={handleFileChange}
                              accept="image/*"
                              style={{
                                position: 'absolute',
                                width: '100%',
                                height: '100%',
                                opacity: 0,
                                cursor: 'pointer',
                                zIndex: 2
                              }}
                            />
                            <div
                              onClick={() => fileInputRef.current?.click()}
                              style={{
                                border: `1px solid ${darkMode ? '#495057' : '#dee2e6'}`,
                                borderRadius: '8px',
                                padding: '10px 12px',
                                backgroundColor: darkMode ? '#212529' : '#fff',
                                color: darkMode ? '#fff' : '#212529',
                                cursor: 'pointer',
                                minHeight: '38px',
                                display: 'flex',
                                alignItems: 'center'
                              }}
                            >
                              {selectedFile ? (
                                <span style={{ fontSize: '0.875rem' }}>{selectedFile.name}</span>
                              ) : (
                                <span style={{ fontSize: '0.875rem', color: darkMode ? '#999' : '#6c757d' }}>
                                  {t('noFileSelected')}
                                </span>
                              )}
                            </div>
                          </div>
                        </Form.Group>
                        {activeTab === 'upload' && capturedImagePreview && (
                          <div className="my-3">
                             <p className={`small mb-2 ${darkMode ? 'text-light' : 'text-muted'}`} style={{ opacity: darkMode ? 0.8 : 1 }}>{t('preview')}</p>
                             <Image 
                               src={capturedImagePreview} 
                               thumbnail 
                               style={{ 
                                 maxHeight: '300px', 
                                 borderRadius: '8px',
                                 boxShadow: '0 2px 8px rgba(0,0,0,0.1)'
                               }} 
                             />
                          </div>
                        )}
                        <Button 
                          variant="primary" 
                          onClick={handleUpload} 
                          disabled={loading || !selectedFile}
                          style={{ 
                            borderRadius: '8px', 
                            padding: '10px 24px',
                            fontWeight: '500',
                            fontSize: '0.95rem',
                            boxShadow: '0 2px 6px rgba(102, 126, 234, 0.25)'
                          }}
                        >
                          {loading ? (
                            <>
                              <Spinner as="span" size="sm" className="me-2" />
                              {t('recognizing')}
                            </>
                          ) : (
                            `🔍 ${t('recognizeFromFile')}`
                          )}
                        </Button>
                      </Card.Body>
                    </Tab>

                    <Tab eventKey="webcam" title={`📸 ${t('recognize')}`}>
                      <Card.Body style={{ padding: '2rem' }}>
                          <div className="mb-3" style={{ 
                            position: 'relative', 
                            minHeight: '300px', 
                            backgroundColor: darkMode ? '#2d2d2d' : '#f5f5f5', 
                            border: darkMode ? '2px dashed #555' : '2px dashed #ddd', 
                            borderRadius: '12px',
                            overflow: 'hidden',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center'
                          }}>
                              <Image
                                  ref={videoStreamRef}
                                  src={`${API_URL}/video_feed`}
                                  alt="Live webcam feed"
                                  fluid
                                  rounded
                                  crossOrigin="anonymous" 
                                  style={{
                                      display: capturedImagePreview ? 'none' : 'block',
                                      width: '100%',
                                      maxHeight: '400px',
                                      objectFit: 'contain'
                                  }}
                                  onError={(e) => { 
                                    e.target.style.display = 'none'; 
                                    setError('Không thể tải video stream. Kiểm tra kết nối và webcam trên Pi.'); 
                                  }}
                                  onLoad={() => { if (!capturedImagePreview) setError(''); }}
                              />
                              {capturedImagePreview && (
                                  <Image
                                      src={capturedImagePreview}
                                      alt="Captured frame"
                                      fluid
                                      rounded
                                      style={{ 
                                        width: '100%',
                                        maxHeight: '400px',
                                        objectFit: 'contain',
                                        borderRadius: '8px'
                                      }}
                                  />
                              )}
                              <canvas ref={canvasRef} style={{ display: 'none' }} />
                          </div>

                          {!capturedImageBlob ? (
                              <Button 
                                variant="info" 
                                onClick={handleCaptureFrame} 
                                disabled={loading}
                                style={{ 
                                  borderRadius: '8px', 
                                  padding: '10px 24px',
                                  fontWeight: '500',
                                  fontSize: '0.95rem'
                                }}
                              >
                                  📸 {t('capture')}
                              </Button>
                          ) : (
                              <div className="d-flex gap-2 justify-content-center">
                                  <Button 
                                    variant="secondary" 
                                    onClick={() => {
                                      setCapturedImageBlob(null); 
                                      if (capturedImagePreview) URL.revokeObjectURL(capturedImagePreview); 
                                      setCapturedImagePreview(null); 
                                      setError(''); 
                                      setDishData(null);
                                    }} 
                                    disabled={loading}
                                    style={{ 
                                      borderRadius: '8px', 
                                      padding: '10px 24px',
                                      fontWeight: '500',
                                      fontSize: '0.95rem'
                                    }}
                                  >
                                      🔄 {t('recapture')}
                                  </Button>
                                  <Button 
                                    variant="success" 
                                    onClick={handleRecognizeCaptured} 
                                    disabled={loading}
                                    style={{ 
                                      borderRadius: '8px', 
                                      padding: '10px 24px',
                                      fontWeight: '500',
                                      fontSize: '0.95rem',
                                      boxShadow: '0 2px 6px rgba(40, 167, 69, 0.25)'
                                    }}
                                  >
                                      {loading ? (
                                        <>
                                          <Spinner as="span" size="sm" className="me-2" />
                                          {t('recognizing')}
                                        </>
                                      ) : (
                                        `🔍 ${t('recognizeThis')}`
                                      )}
                                  </Button>
                              </div>
                          )}
                      </Card.Body>
                    </Tab>

                    {/* --- TAB LỊCH SỬ - CHỈ HIỂN THỊ KHI ĐÃ ĐĂNG NHẬP --- */}
                    {isLoggedIn && (
                      <Tab eventKey="history" title={`📚 ${t('history')}`}>
                        {renderHistoryTab()}
                      </Tab>
                    )}

                  </Tabs>
                </Card>
                
                {renderResults()}
              </>
          </Col>
          )}

          {currentView === 'login' && (
            <Col md={6} lg={5} xl={4}>
                <Card className={`shadow-sm ${darkMode ? 'bg-dark text-light border-secondary' : ''}`} style={{ border: 'none', borderRadius: '12px' }}>
                  <Card.Header className={`text-center border-0 pt-4 pb-2 ${darkMode ? 'bg-dark' : 'bg-white'}`}>
                    <h3 className="mb-0" style={{ fontWeight: '600', color: darkMode ? '#fff' : '#333' }}>{t('loginTitle')}</h3>
                  </Card.Header>
                  <Card.Body className="px-4 pb-4">
                    <Form onSubmit={handleLogin}>
                      <Form.Group className="mb-3">
                        <Form.Label style={{ fontWeight: '500', fontSize: '0.9rem', color: darkMode ? '#ccc' : '#555' }}>{t('username')}</Form.Label>
                        <Form.Control 
                          type="text" 
                          value={username} 
                          onChange={(e) => setUsername(e.target.value)} 
                          required 
                          className={darkMode ? 'bg-dark text-light border-secondary' : ''}
                          style={{ borderRadius: '8px', padding: '10px 12px', border: darkMode ? '1.5px solid #555' : '1.5px solid #ddd' }}
                        />
                      </Form.Group>
                      <Form.Group className="mb-4">
                        <Form.Label style={{ fontWeight: '500', fontSize: '0.9rem', color: darkMode ? '#ccc' : '#555' }}>{t('password')}</Form.Label>
                        <Form.Control 
                          type="password" 
                          value={password} 
                          onChange={(e) => setPassword(e.target.value)} 
                          required 
                          className={darkMode ? 'bg-dark text-light border-secondary' : ''}
                          style={{ borderRadius: '8px', padding: '10px 12px', border: darkMode ? '1.5px solid #555' : '1.5px solid #ddd' }}
                        />
                      </Form.Group>
                      <div className="d-flex gap-2 mb-3">
                        <Button 
                          variant="primary" 
                          type="submit" 
                          disabled={loading}
                          className="flex-fill"
                          style={{ borderRadius: '8px', padding: '10px', fontWeight: '500' }}
                        >
                          {loading ? <Spinner as="span" size="sm" /> : t('login')}
                        </Button>
                        <Button 
                          variant="outline-secondary" 
                          onClick={() => setCurrentView('main')}
                          style={{ borderRadius: '8px', padding: '10px', fontWeight: '500' }}
                        >
                          {t('back')}
                        </Button>
                      </div>
                      <div className="text-center">
                        <p className={`mb-0 ${darkMode ? 'text-light' : 'text-muted'}`} style={{ fontSize: '0.9rem', opacity: darkMode ? 0.8 : 1, display: 'inline-flex', alignItems: 'center', gap: '4px', flexWrap: 'wrap', justifyContent: 'center' }}>
                          <span>{t('noAccount')}</span>
                          <Button 
                            variant="link" 
                            className="p-0 text-decoration-none" 
                            onClick={() => { setUsername(''); setPassword(''); setCurrentView('register'); }}
                            style={{ fontWeight: '500', color: darkMode ? '#6c9eff' : undefined, fontSize: '0.9rem', padding: 0, lineHeight: '1.5' }}
                          >
                            {t('registerNow')}
                          </Button>
                        </p>
                      </div>
                    </Form>
                  </Card.Body>
                </Card>
            </Col>
          )}

          {currentView === 'register' && (
            <Col md={6} lg={5} xl={4}>
                <Card className={`shadow-sm ${darkMode ? 'bg-dark text-light border-secondary' : ''}`} style={{ border: 'none', borderRadius: '12px' }}>
                  <Card.Header className={`text-center border-0 pt-4 pb-2 ${darkMode ? 'bg-dark' : 'bg-white'}`}>
                    <h3 className="mb-0" style={{ fontWeight: '600', color: darkMode ? '#fff' : '#333' }}>{t('registerTitle')}</h3>
                  </Card.Header>
                  <Card.Body className="px-4 pb-4">
                    <Form onSubmit={handleRegister}>
                      <Form.Group className="mb-3">
                        <Form.Label style={{ fontWeight: '500', fontSize: '0.9rem', color: darkMode ? '#ccc' : '#555' }}>{t('username')}</Form.Label>
                        <Form.Control 
                          type="text" 
                          value={username} 
                          onChange={(e) => setUsername(e.target.value)} 
                          required 
                          className={darkMode ? 'bg-dark text-light border-secondary' : ''}
                          style={{ borderRadius: '8px', padding: '10px 12px', border: darkMode ? '1.5px solid #555' : '1.5px solid #ddd' }}
                        />
                      </Form.Group>
                      <Form.Group className="mb-4">
                        <Form.Label style={{ fontWeight: '500', fontSize: '0.9rem', color: darkMode ? '#ccc' : '#555' }}>{t('password')}</Form.Label>
                        <Form.Control 
                          type="password" 
                          value={password} 
                          onChange={(e) => setPassword(e.target.value)} 
                          required 
                          className={darkMode ? 'bg-dark text-light border-secondary' : ''}
                          style={{ borderRadius: '8px', padding: '10px 12px', border: darkMode ? '1.5px solid #555' : '1.5px solid #ddd' }}
                        />
                      </Form.Group>
                      <div className="d-flex gap-2 mb-3">
                        <Button 
                          variant="primary" 
                          type="submit" 
                          disabled={loading}
                          className="flex-fill"
                          style={{ borderRadius: '8px', padding: '10px', fontWeight: '500' }}
                        >
                          {loading ? <Spinner as="span" size="sm" /> : t('register')}
                        </Button>
                        <Button 
                          variant="outline-secondary" 
                          onClick={() => setCurrentView('main')}
                          style={{ borderRadius: '8px', padding: '10px', fontWeight: '500' }}
                        >
                          {t('back')}
                        </Button>
                      </div>
                      <div className="text-center">
                        <p className={`mb-0 ${darkMode ? 'text-light' : 'text-muted'}`} style={{ fontSize: '0.9rem', opacity: darkMode ? 0.8 : 1, display: 'inline-flex', alignItems: 'center', gap: '4px', flexWrap: 'wrap', justifyContent: 'center' }}>
                          <span>{t('haveAccount')}</span>
                          <Button 
                            variant="link" 
                            className="p-0 text-decoration-none" 
                            onClick={() => { setUsername(''); setPassword(''); setCurrentView('login'); }}
                            style={{ fontWeight: '500', color: darkMode ? '#6c9eff' : undefined, fontSize: '0.9rem', padding: 0, lineHeight: '1.5' }}
                          >
                            {t('login')}
                          </Button>
                        </p>
                      </div>
                    </Form>
                  </Card.Body>
                </Card>
            </Col>
          )}

        </Row>
      </Container>

      {/* Modal hiển thị chi tiết món ăn từ lịch sử */}
      <Modal 
        show={showHistoryModal} 
        onHide={() => {
          setShowHistoryModal(false);
          setSelectedHistoryItem(null);
        }}
        size="lg"
        centered
      >
        <Modal.Header 
          closeButton 
          className={darkMode ? 'bg-dark text-light border-secondary' : ''}
        >
          <Modal.Title>{selectedHistoryItem?.name}</Modal.Title>
        </Modal.Header>
        <Modal.Body className={darkMode ? 'bg-dark text-light' : ''} style={{ maxHeight: '70vh', overflowY: 'auto' }}>
          {selectedHistoryItem && (
            <>
              <Image 
                src={selectedHistoryItem.image_url || 'https://via.placeholder.com/600x300.png?text=Ảnh+món+ăn'} 
                fluid 
                rounded
                className="mb-3"
                alt={selectedHistoryItem.name}
              />
              
              {selectedHistoryItem.description && (
                <>
                  <p className="mb-3">{selectedHistoryItem.description}</p>
                  <hr className={darkMode ? 'border-secondary' : ''} />
                </>
              )}
              
              {selectedHistoryItem.ingredients && Array.isArray(selectedHistoryItem.ingredients) && selectedHistoryItem.ingredients.length > 0 ? (
                <>
                  <h5 className="mb-3">{t('ingredients')}</h5>
                  <ListGroup variant="flush" className={darkMode ? 'bg-dark' : ''}>
                    {selectedHistoryItem.ingredients.map((ing, idx) => (
                      <ListGroup.Item key={`history-ingredient-${selectedHistoryItem.history_id}-${idx}-${ing.name}`} className={darkMode ? 'bg-dark text-light border-secondary' : ''}>
                        <strong>{ing.name}:</strong> {ing.quantity}
                      </ListGroup.Item>
                    ))}
                  </ListGroup>
                  <hr className={darkMode ? 'border-secondary' : ''} />
                </>
              ) : (
                <div className="mb-3">
                  <p className="text-muted">{language === 'vi' ? 'Đang tải nguyên liệu...' : 'Loading ingredients...'}</p>
                </div>
              )}
              
              {selectedHistoryItem.instructions && Array.isArray(selectedHistoryItem.instructions) && selectedHistoryItem.instructions.length > 0 ? (
                <>
                  <h5 className="mb-3">{t('steps')}</h5>
                  {selectedHistoryItem.instructions.map((step, idx) => (
                    <div key={`history-step-${selectedHistoryItem.history_id}-${step.step_number}-${idx}`} className="mb-4">
                      <h6>{t('step')} {step.step_number}</h6>
                      <p>{step.description}</p>
                      {step.image_url && (
                        <Image 
                          src={step.image_url} 
                          rounded 
                          fluid 
                          alt={`${t('step')} ${step.step_number}`}
                          className="mt-2"
                          style={{ maxHeight: '300px', objectFit: 'contain' }}
                        />
                      )}
                    </div>
                  ))}
                </>
              ) : (
                <div className="mb-3">
                  <p className="text-muted">{language === 'vi' ? 'Đang tải các bước thực hiện...' : 'Loading steps...'}</p>
                </div>
              )}
            </>
          )}
        </Modal.Body>
        <Modal.Footer className={darkMode ? 'bg-dark border-secondary' : ''}>
          <Button 
            variant="secondary" 
            onClick={() => {
              setShowHistoryModal(false);
              setSelectedHistoryItem(null);
            }}
          >
            {t('back')}
          </Button>
        </Modal.Footer>
      </Modal>
    </>
  );
}

export default App;