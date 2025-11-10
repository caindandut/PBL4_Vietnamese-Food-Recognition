-- =============================================== --
-- PHẦN 1: TẠO CẤU TRÚC BẢNG
-- =============================================== --
CREATE DATABASE IF NOT EXISTS vnfood;
USE vnfood;

-- Tạo bảng dishes
CREATE TABLE dishes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    image_url VARCHAR(255),
    class_id INT NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tạo bảng ingredients
CREATE TABLE ingredients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE
);

-- Tạo bảng dish_ingredients
CREATE TABLE dish_ingredients (
    dish_id INT,
    ingredient_id INT,
    quantity VARCHAR(100) NOT NULL,
    PRIMARY KEY (dish_id, ingredient_id),
    FOREIGN KEY (dish_id) REFERENCES dishes(id) ON DELETE CASCADE,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE CASCADE
);

-- Tạo bảng instructions
CREATE TABLE instructions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    dish_id INT,
    step_number INT NOT NULL,
    description TEXT NOT NULL,
    image_url VARCHAR(255), -- Thêm cột image_url
    FOREIGN KEY (dish_id) REFERENCES dishes(id) ON DELETE CASCADE
);


-- =============================================== --
-- PHẦN 2: THÊM DỮ LIỆU CỦA 25 MÓN ĂN
-- =============================================== --

-- ========== 0. Bánh Bèo ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Bèo', 'Một loại bánh làm từ bột gạo hấp trong chén nhỏ, ăn kèm tôm chấy, mỡ hành và nước mắm chua ngọt.', 'https://example.com/images/dishes/banh_beo.jpg', 0);
INSERT IGNORE INTO ingredients (name) VALUES ('Bột gạo'), ('Tôm tươi'), ('Hành lá'), ('Nước mắm'), ('Đường'), ('Tỏi'), ('Ớt');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 0), (SELECT id FROM ingredients WHERE name = 'Bột gạo'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 0), (SELECT id FROM ingredients WHERE name = 'Tôm tươi'), '150g'),
    ((SELECT id FROM dishes WHERE class_id = 0), (SELECT id FROM ingredients WHERE name = 'Hành lá'), '50g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 0), 1, 'Pha bột gạo với nước, để bột nghỉ. Tôm luộc, bóc vỏ, giã nhỏ rồi rang khô làm tôm chấy.', 'https://example.com/images/steps/banh_beo_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 0), 2, 'Đổ bột vào các chén nhỏ và đem hấp chín. Làm mỡ hành bằng cách phi hành lá với dầu nóng.', 'https://example.com/images/steps/banh_beo_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 0), 3, 'Pha nước mắm chua ngọt. Khi ăn, cho tôm chấy, mỡ hành lên bánh và chan nước mắm.', 'https://example.com/images/steps/banh_beo_step3.jpg');

-- ========== 1. Bánh Bột Lọc ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Bột Lọc', 'Bánh có vỏ ngoài trong suốt làm từ bột năng, nhân tôm thịt, thường được gói trong lá chuối và hấp chín.', 'https://example.com/images/dishes/banh_bot_loc.jpg', 1);
INSERT IGNORE INTO ingredients (name) VALUES ('Bột năng'), ('Tôm'), ('Thịt ba chỉ'), ('Mộc nhĩ'), ('Lá chuối');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 1), (SELECT id FROM ingredients WHERE name = 'Bột năng'), '300g'),
    ((SELECT id FROM dishes WHERE class_id = 1), (SELECT id FROM ingredients WHERE name = 'Tôm'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 1), (SELECT id FROM ingredients WHERE name = 'Thịt ba chỉ'), '150g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 1), 1, 'Nhào bột năng với nước sôi cho dẻo mịn. Tôm và thịt ba chỉ thái nhỏ, xào với mộc nhĩ và gia vị để làm nhân.', 'https://example.com/images/steps/banh_bot_loc_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 1), 2, 'Lấy một phần bột, dàn mỏng, cho nhân vào giữa và gói lại. Dùng lá chuối gói bánh.', 'https://example.com/images/steps/banh_bot_loc_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 1), 3, 'Hấp bánh trong khoảng 20-25 phút cho đến khi vỏ bánh trong lại. Dùng với nước mắm chua ngọt.', 'https://example.com/images/steps/banh_bot_loc_step3.jpg');

-- ========== 2. Bánh Căn ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Căn', 'Bánh được nướng trong khuôn đất nung, làm từ bột gạo, thường có nhân trứng, tôm hoặc mực, ăn kèm nước chấm và rau sống.', 'https://example.com/images/dishes/banh_can.jpg', 2);
INSERT IGNORE INTO ingredients (name) VALUES ('Trứng cút'), ('Mỡ hành'), ('Xoài xanh');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 2), (SELECT id FROM ingredients WHERE name = 'Bột gạo'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 2), (SELECT id FROM ingredients WHERE name = 'Trứng cút'), '20 quả'),
    ((SELECT id FROM dishes WHERE class_id = 2), (SELECT id FROM ingredients WHERE name = 'Tôm'), '200g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 2), 1, 'Pha bột gạo với nước và một ít cơm nguội xay nhuyễn, để bột nghỉ.', 'https://example.com/images/steps/banh_can_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 2), 2, 'Làm nóng khuôn bánh căn, thoa một lớp dầu. Đổ bột vào gần đầy khuôn.', 'https://example.com/images/steps/banh_can_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 2), 3, 'Nhanh tay cho nhân (tôm, trứng cút) vào, đậy nắp và nướng cho đến khi bánh chín vàng. Ăn nóng với nước mắm pha loãng và xoài xanh bào sợi.', 'https://example.com/images/steps/banh_can_step3.jpg');

-- ========== 3. Bánh Canh ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Canh', 'Một món súp với sợi bánh to và dai làm từ bột gạo hoặc bột lọc, nước dùng hầm từ xương, ăn kèm chả cá, thịt, giò heo.', 'https://example.com/images/dishes/banh_canh.jpg', 3);
INSERT IGNORE INTO ingredients (name) VALUES ('Sợi bánh canh'), ('Xương heo'), ('Chả cá'), ('Hành ngò');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 3), (SELECT id FROM ingredients WHERE name = 'Sợi bánh canh'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 3), (SELECT id FROM ingredients WHERE name = 'Xương heo'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 3), (SELECT id FROM ingredients WHERE name = 'Chả cá'), '200g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 3), 1, 'Hầm xương heo để lấy nước dùng ngọt. Nêm nếm gia vị cho vừa ăn.', 'https://example.com/images/steps/banh_canh_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 3), 2, 'Luộc sợi bánh canh cho chín mềm rồi vớt ra. Tôm luộc, bóc vỏ. Chả cá chiên vàng, thái miếng.', 'https://example.com/images/steps/banh_canh_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 3), 3, 'Cho bánh canh vào tô, thêm tôm, chả cá, hành ngò rồi chan nước dùng nóng. Ăn kèm tiêu và ớt.', 'https://example.com/images/steps/banh_canh_step3.jpg');

-- ========== 4. Bánh Chưng ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Chưng', 'Loại bánh truyền thống trong ngày Tết Việt Nam, làm từ gạo nếp, đậu xanh, thịt lợn, được gói trong lá dong và luộc chín trong nhiều giờ.', 'https://example.com/images/dishes/banh_chung.jpg', 4);
INSERT IGNORE INTO ingredients (name) VALUES ('Gạo nếp'), ('Đậu xanh'), ('Lá dong'), ('Tiêu, muối');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 4), (SELECT id FROM ingredients WHERE name = 'Gạo nếp'), '1kg'),
    ((SELECT id FROM dishes WHERE class_id = 4), (SELECT id FROM ingredients WHERE name = 'Đậu xanh'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 4), (SELECT id FROM ingredients WHERE name = 'Thịt ba chỉ'), '500g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 4), 1, 'Gạo nếp và đậu xanh ngâm qua đêm. Thịt ba chỉ thái miếng to, ướp với tiêu, muối.', 'https://example.com/images/steps/banh_chung_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 4), 2, 'Xếp lá dong vào khuôn, lần lượt cho một lớp gạo, một lớp đậu xanh, thịt vào giữa, rồi lại một lớp đậu xanh và một lớp gạo.', 'https://example.com/images/steps/banh_chung_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 4), 3, 'Gói bánh chặt tay, dùng lạt tre buộc lại. Luộc bánh trong nồi lớn ngập nước khoảng 8-10 tiếng.', 'https://example.com/images/steps/banh_chung_step3.jpg');

-- ========== 5. Bánh Cuốn ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Cuốn', 'Bánh làm từ bột gạo tráng mỏng trên nồi hấp, nhân thịt băm và mộc nhĩ, ăn kèm chả lụa, hành phi và nước mắm chua ngọt.', 'https://example.com/images/dishes/banh_cuon.jpg', 5);
INSERT IGNORE INTO ingredients (name) VALUES ('Thịt nạc vai'), ('Hành phi'), ('Chả lụa');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 5), (SELECT id FROM ingredients WHERE name = 'Bột gạo'), '300g'),
    ((SELECT id FROM dishes WHERE class_id = 5), (SELECT id FROM ingredients WHERE name = 'Thịt nạc vai'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 5), (SELECT id FROM ingredients WHERE name = 'Hành phi'), '50g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 5), 1, 'Thịt nạc vai và mộc nhĩ băm nhỏ, xào chín với gia vị để làm nhân.', 'https://example.com/images/steps/banh_cuon_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 5), 2, 'Pha bột gạo với nước. Dùng nồi hấp chuyên dụng, căng một lớp vải trên miệng nồi. Múc bột láng một lớp thật mỏng trên mặt vải, đậy vung hấp chín.', 'https://example.com/images/steps/banh_cuon_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 5), 3, 'Dùng que tre lấy bánh ra, cho nhân vào và cuốn lại. Rắc hành phi lên trên, ăn kèm chả lụa và nước mắm pha loãng.', 'https://example.com/images/steps/banh_cuon_step3.jpg');

-- ========== 6. Bánh Đúc ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Đúc', 'Bánh làm từ bột gạo, có thể có thêm lạc. Thường ăn nguội, chấm với tương bần hoặc ăn nóng với canh riêu, thịt băm.', 'https://example.com/images/dishes/banh_duc.jpg', 6);
INSERT IGNORE INTO ingredients (name) VALUES ('Bột gạo tẻ'), ('Vôi tôi'), ('Lạc'), ('Tương bần');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 6), (SELECT id FROM ingredients WHERE name = 'Bột gạo tẻ'), '300g'),
    ((SELECT id FROM dishes WHERE class_id = 6), (SELECT id FROM ingredients WHERE name = 'Bột năng'), '50g'),
    ((SELECT id FROM dishes WHERE class_id = 6), (SELECT id FROM ingredients WHERE name = 'Lạc'), '100g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 6), 1, 'Hòa vôi tôi với nước, để lắng lấy nước vôi trong. Trộn bột gạo, bột năng với nước vôi trong và nước lọc.', 'https://example.com/images/steps/banh_duc_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 6), 2, 'Bắc hỗn hợp bột lên bếp, khuấy đều tay trên lửa nhỏ cho đến khi bột đặc và sánh lại. Cho lạc rang vào khuấy cùng.', 'https://example.com/images/steps/banh_duc_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 6), 3, 'Đổ bột ra khuôn, để nguội cho bánh đông lại. Khi ăn cắt miếng vừa, chấm với tương bần.', 'https://example.com/images/steps/banh_duc_step3.jpg');

-- ========== 7. Bánh Giò ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Giò', 'Bánh có hình chóp nón, vỏ làm từ bột gạo tẻ, nhân thịt băm, mộc nhĩ, hành khô, được gói trong lá chuối và hấp chín.', 'https://example.com/images/dishes/banh_gio.jpg', 7);
INSERT IGNORE INTO ingredients (name) VALUES ('Hành khô');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 7), (SELECT id FROM ingredients WHERE name = 'Bột gạo tẻ'), '300g'),
    ((SELECT id FROM dishes WHERE class_id = 7), (SELECT id FROM ingredients WHERE name = 'Thịt nạc vai'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 7), (SELECT id FROM ingredients WHERE name = 'Mộc nhĩ'), '30g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 7), 1, 'Hòa bột gạo với nước và một ít dầu ăn, khuấy trên bếp cho bột hơi sệt lại. Xào thịt băm, mộc nhĩ, hành khô để làm nhân.', 'https://example.com/images/steps/banh_gio_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 7), 2, 'Xếp lá chuối thành hình phễu. Múc một lớp bột vào, cho nhân vào giữa rồi múc thêm một lớp bột phủ lên.', 'https://example.com/images/steps/banh_gio_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 7), 3, 'Gói lá chuối lại thành hình chóp nón và đem hấp cách thủy khoảng 45-60 phút. Bánh ăn nóng.', 'https://example.com/images/steps/banh_gio_step3.jpg');

-- ========== 8. Bánh Khọt ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Khọt', 'Loại bánh nhỏ, giòn rụm làm từ bột gạo, nước cốt dừa, có nhân tôm, được chiên trong khuôn, ăn kèm rau sống và nước mắm.', 'https://example.com/images/dishes/banh_khot.jpg', 8);
INSERT IGNORE INTO ingredients (name) VALUES ('Nước cốt dừa'), ('Bột nghệ');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 8), (SELECT id FROM ingredients WHERE name = 'Bột gạo'), '250g'),
    ((SELECT id FROM dishes WHERE class_id = 8), (SELECT id FROM ingredients WHERE name = 'Nước cốt dừa'), '200ml'),
    ((SELECT id FROM dishes WHERE class_id = 8), (SELECT id FROM ingredients WHERE name = 'Tôm'), '200g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 8), 1, 'Trộn đều bột gạo, nước cốt dừa, bột nghệ, hành lá thái nhỏ và nêm gia vị. Để bột nghỉ 30 phút.', 'https://example.com/images/steps/banh_khot_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 8), 2, 'Làm nóng khuôn bánh khọt, cho dầu ăn vào. Đổ bột vào khuôn, đặt một con tôm lên trên.', 'https://example.com/images/steps/banh_khot_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 8), 3, 'Đậy nắp và chiên cho đến khi vành bánh vàng giòn, bột chín. Ăn kèm rau sống và nước mắm chua ngọt.', 'https://example.com/images/steps/banh_khot_step3.jpg');

-- ========== 9. Bánh Mì ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Mì', 'Ổ bánh mì baguette đặc trưng của Việt Nam với vỏ giòn, ruột mềm, kẹp nhiều loại nhân như thịt, chả, pate, dưa góp và rau thơm.', 'https://example.com/images/dishes/banh_mi.jpg', 9);
INSERT IGNORE INTO ingredients (name) VALUES ('Bánh mì baguette'), ('Thịt nướng'), ('Pate gan'), ('Dưa góp'), ('Ngò rí');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 9), (SELECT id FROM ingredients WHERE name = 'Bánh mì baguette'), '1 ổ'),
    ((SELECT id FROM dishes WHERE class_id = 9), (SELECT id FROM ingredients WHERE name = 'Thịt nướng'), '100g'),
    ((SELECT id FROM dishes WHERE class_id = 9), (SELECT id FROM ingredients WHERE name = 'Pate gan'), '30g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 9), 1, 'Xẻ dọc ổ bánh mì. Có thể nướng lại cho nóng giòn.', 'https://example.com/images/steps/banh_mi_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 9), 2, 'Phết một lớp pate, mayonnaise (nếu có) vào trong lòng bánh mì.', 'https://example.com/images/steps/banh_mi_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 9), 3, 'Lần lượt xếp thịt, chả, dưa góp, ngò rí vào. Thêm tương ớt hoặc xì dầu tùy thích.', 'https://example.com/images/steps/banh_mi_step3.jpg');

-- ========== 10. Bánh Pía ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Pía', 'Đặc sản Sóc Trăng, có lớp vỏ xốp nhiều lớp, nhân sầu riêng, đậu xanh và trứng muối.', 'https://example.com/images/dishes/banh_pia.jpg', 10);
INSERT IGNORE INTO ingredients (name) VALUES ('Bột mì'), ('Sầu riêng'), ('Lòng đỏ trứng muối'), ('Mỡ heo');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 10), (SELECT id FROM ingredients WHERE name = 'Bột mì'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 10), (SELECT id FROM ingredients WHERE name = 'Sầu riêng'), '300g'),
    ((SELECT id FROM dishes WHERE class_id = 10), (SELECT id FROM ingredients WHERE name = 'Lòng đỏ trứng muối'), '10 quả');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 10), 1, 'Làm vỏ bánh bằng cách trộn bột mì, nước, đường và dầu ăn thành hai loại bột (bột nước và bột dầu) riêng biệt.', 'https://example.com/images/steps/banh_pia_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 10), 2, 'Cán mỏng bột nước, cho bột dầu vào giữa, gói lại và cán nhiều lần để tạo lớp. Trộn đậu xanh, sầu riêng, đường để làm nhân.', 'https://example.com/images/steps/banh_pia_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 10), 3, 'Bọc nhân và trứng muối vào trong vỏ bánh, tạo hình tròn dẹt. Nướng bánh cho đến khi vàng đều.', 'https://example.com/images/steps/banh_pia_step3.jpg');

-- ========== 11. Bánh Tét ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Tét', 'Tương tự bánh chưng nhưng có hình trụ dài, phổ biến ở miền Nam. Nguyên liệu chính là gạo nếp, đậu xanh, thịt mỡ, gói trong lá chuối.', 'https://example.com/images/dishes/banh_tet.jpg', 11);
INSERT IGNORE INTO ingredients (name) VALUES ('Dây lạt');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 11), (SELECT id FROM ingredients WHERE name = 'Gạo nếp'), '1kg'),
    ((SELECT id FROM dishes WHERE class_id = 11), (SELECT id FROM ingredients WHERE name = 'Đậu xanh'), '400g'),
    ((SELECT id FROM dishes WHERE class_id = 11), (SELECT id FROM ingredients WHERE name = 'Thịt ba chỉ'), '400g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 11), 1, 'Gạo nếp, đậu xanh ngâm mềm. Thịt ướp gia vị. Có thể xào sơ gạo nếp với nước cốt dừa.', 'https://example.com/images/steps/banh_tet_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 11), 2, 'Trải lá chuối, cho gạo nếp, đậu xanh và thịt vào. Cuốn tròn và chặt tay thành hình trụ.', 'https://example.com/images/steps/banh_tet_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 11), 3, 'Dùng dây lạt buộc chặt đòn bánh. Luộc bánh ngập nước từ 6-8 tiếng. Khi ăn cắt thành khoanh tròn.', 'https://example.com/images/steps/banh_tet_step3.jpg');

-- ========== 12. Bánh Tráng Nướng ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Tráng Nướng', 'Được mệnh danh là "pizza Việt Nam", là một món ăn đường phố gồm bánh tráng, trứng, mỡ hành, tép khô, và các loại topping khác nướng trên bếp than.', 'https://example.com/images/dishes/banh_trang_nuong.jpg', 12);
INSERT IGNORE INTO ingredients (name) VALUES ('Bánh tráng'), ('Tép khô'), ('Tương ớt');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 12), (SELECT id FROM ingredients WHERE name = 'Bánh tráng'), '1 cái'),
    ((SELECT id FROM dishes WHERE class_id = 12), (SELECT id FROM ingredients WHERE name = 'Trứng cút'), '2 quả'),
    ((SELECT id FROM dishes WHERE class_id = 12), (SELECT id FROM ingredients WHERE name = 'Tép khô'), '1 muỗng');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 12), 1, 'Đặt bánh tráng lên vỉ nướng trên bếp than hồng.', 'https://example.com/images/steps/banh_trang_nuong_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 12), 2, 'Đập trứng cút lên mặt bánh, dùng muỗng tán đều. Nhanh tay rắc hành lá, tép khô, và các topping khác.', 'https://example.com/images/steps/banh_trang_nuong_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 12), 3, 'Nướng đến khi bánh tráng giòn và trứng chín. Gập đôi bánh lại, thêm tương ớt và mayonnaise rồi thưởng thức.', 'https://example.com/images/steps/banh_trang_nuong_step3.jpg');

-- ========== 13. Bánh Xèo ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bánh Xèo', 'Bánh có lớp vỏ vàng, giòn rụm làm từ bột gạo và bột nghệ, nhân tôm, thịt, giá đỗ, được chiên trên chảo lớn.', 'https://example.com/images/dishes/banh_xeo.jpg', 13);
INSERT IGNORE INTO ingredients (name) VALUES ('Giá đỗ'), ('Rau sống');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 13), (SELECT id FROM ingredients WHERE name = 'Bột gạo'), '250g'),
    ((SELECT id FROM dishes WHERE class_id = 13), (SELECT id FROM ingredients WHERE name = 'Tôm'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 13), (SELECT id FROM ingredients WHERE name = 'Thịt ba chỉ'), '150g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 13), 1, 'Pha bột gạo, bột nghệ, nước cốt dừa, hành lá. Để bột nghỉ. Tôm, thịt xào sơ.', 'https://example.com/images/steps/banh_xeo_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 13), 2, 'Làm nóng chảo với nhiều dầu. Cho tôm, thịt vào rồi đổ một lớp bột mỏng, tráng đều chảo. Cho giá đỗ vào.', 'https://example.com/images/steps/banh_xeo_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 13), 3, 'Đậy vung khoảng 1-2 phút cho bánh chín. Mở vung, chiên đến khi vỏ bánh vàng giòn. Gập đôi bánh lại. Ăn kèm rau sống và nước mắm chua ngọt.', 'https://example.com/images/steps/banh_xeo_step3.jpg');

-- ========== 14. Bún Bò Huế ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bún Bò Huế', 'Một món bún đặc sản của Huế với nước dùng đậm đà vị sả, mắm ruốc, và vị cay nồng đặc trưng. Ăn kèm bắp bò, giò heo, chả cua.', 'https://example.com/images/dishes/bun_bo_hue.jpg', 14);
INSERT IGNORE INTO ingredients (name) VALUES ('Bún sợi to'), ('Bắp bò'), ('Giò heo'), ('Sả'), ('Mắm ruốc Huế');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 14), (SELECT id FROM ingredients WHERE name = 'Bún sợi to'), '1kg'),
    ((SELECT id FROM dishes WHERE class_id = 14), (SELECT id FROM ingredients WHERE name = 'Bắp bò'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 14), (SELECT id FROM ingredients WHERE name = 'Mắm ruốc Huế'), '50g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 14), 1, 'Hầm xương bò, bắp bò, giò heo. Phi thơm sả, ớt, điều màu rồi cho vào nồi nước dùng.', 'https://example.com/images/steps/bun_bo_hue_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 14), 2, 'Pha loãng mắm ruốc với nước, để lắng rồi gạn lấy phần nước trong cho vào nồi. Nêm nếm gia vị.', 'https://example.com/images/steps/bun_bo_hue_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 14), 3, 'Trụng bún, cho vào tô. Xếp thịt bắp bò, giò heo, chả cua lên trên. Chan nước dùng và ăn kèm rau sống.', 'https://example.com/images/steps/bun_bo_hue_step3.jpg');

-- ========== 15. Bún Đậu Mắm Tôm ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Bún Đậu Mắm Tôm', 'Món ăn dân dã gồm bún lá, đậu phụ rán giòn, chả cốm, thịt luộc, dồi trường... chấm với mắm tôm pha chanh, đường, ớt.', 'https://example.com/images/dishes/bun_dau_mam_tom.jpg', 15);
INSERT IGNORE INTO ingredients (name) VALUES ('Bún lá'), ('Đậu phụ'), ('Mắm tôm'), ('Chả cốm'), ('Thịt chân giò luộc'), ('Kinh giới, tía tô');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 15), (SELECT id FROM ingredients WHERE name = 'Bún lá'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 15), (SELECT id FROM ingredients WHERE name = 'Đậu phụ'), '4 bìa'),
    ((SELECT id FROM dishes WHERE class_id = 15), (SELECT id FROM ingredients WHERE name = 'Mắm tôm'), '1 chai nhỏ');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 15), 1, 'Đậu phụ thái miếng, rán vàng giòn. Bún lá cắt miếng vừa ăn. Thịt chân giò luộc chín, thái mỏng. Chả cốm rán vàng.', 'https://example.com/images/steps/bun_dau_mam_tom_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 15), 2, 'Pha mắm tôm: cho mắm tôm, đường, nước cốt chanh, một ít rượu trắng vào bát, đánh đều cho sủi bọt. Thêm ớt và một chút dầu nóng.', 'https://example.com/images/steps/bun_dau_mam_tom_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 15), 3, 'Bày bún, đậu, thịt, chả cốm và rau thơm ra mẹt. Khi ăn chấm trực tiếp vào bát mắm tôm.', 'https://example.com/images/steps/bun_dau_mam_tom_step3.jpg');

-- ========== 16. Cá Kho Tộ ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Cá Kho Tộ', 'Món ăn mặn quen thuộc trong bữa cơm gia đình Việt. Cá (thường là cá lóc, cá basa) được kho trong tộ đất với nước màu, nước mắm, tiêu, tạo nên hương vị đậm đà, màu sắc hấp dẫn.', 'https://example.com/images/dishes/ca_kho_to.jpg', 16);
INSERT IGNORE INTO ingredients (name) VALUES ('Cá lóc'), ('Nước màu dừa'), ('Tiêu');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 16), (SELECT id FROM ingredients WHERE name = 'Cá lóc'), '1 con (khoảng 500g)'),
    ((SELECT id FROM dishes WHERE class_id = 16), (SELECT id FROM ingredients WHERE name = 'Thịt ba chỉ'), '100g'),
    ((SELECT id FROM dishes WHERE class_id = 16), (SELECT id FROM ingredients WHERE name = 'Nước màu dừa'), '2 muỗng');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 16), 1, 'Cá làm sạch, cắt khúc, ướp với nước mắm, đường, tiêu, hành khô băm. Thịt ba chỉ thái miếng.', 'https://example.com/images/steps/ca_kho_to_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 16), 2, 'Thắng một ít đường làm nước màu hoặc dùng nước màu dừa. Xếp thịt ba chỉ xuống đáy tộ, sau đó xếp cá lên trên.', 'https://example.com/images/steps/ca_kho_to_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 16), 3, 'Thêm nước màu, nước mắm và một ít nước sôi. Kho trên lửa nhỏ liu riu cho đến khi cá thấm gia vị và nước kho sệt lại. Rắc tiêu và ớt trước khi dùng.', 'https://example.com/images/steps/ca_kho_to_step3.jpg');

-- ========== 17. Canh Chua ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Canh Chua', 'Món canh đặc trưng của miền Nam với vị chua từ me, ngọt từ dứa, thanh mát từ các loại rau như bạc hà, giá đỗ, cà chua, nấu cùng cá hoặc tôm.', 'https://example.com/images/dishes/canh_chua.jpg', 17);
INSERT IGNORE INTO ingredients (name) VALUES ('Cá diêu hồng'), ('Me chua'), ('Dứa (thơm)'), ('Bạc hà (dọc mùng)');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 17), (SELECT id FROM ingredients WHERE name = 'Cá diêu hồng'), '1 con'),
    ((SELECT id FROM dishes WHERE class_id = 17), (SELECT id FROM ingredients WHERE name = 'Me chua'), '50g'),
    ((SELECT id FROM dishes WHERE class_id = 17), (SELECT id FROM ingredients WHERE name = 'Dứa (thơm)'), '1/4 quả');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 17), 1, 'Cá làm sạch. Me dầm với nước nóng, lọc lấy nước cốt. Dứa, cà chua, bạc hà thái miếng vừa ăn.', 'https://example.com/images/steps/canh_chua_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 17), 2, 'Đun sôi nước, cho cá vào nấu chín rồi vớt ra. Cho nước cốt me, dứa, cà chua vào nồi nước, nêm gia vị.', 'https://example.com/images/steps/canh_chua_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 17), 3, 'Khi nước sôi lại, cho bạc hà, giá đỗ vào. Cuối cùng cho cá trở lại nồi, thêm rau thơm (ngò gai, rau om) và tắt bếp.', 'https://example.com/images/steps/canh_chua_step3.jpg');

-- ========== 18. Cháo Lòng ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Cháo Lòng', 'Món cháo nấu từ gạo và nước luộc lòng, ăn kèm các loại nội tạng lợn như dồi, gan, tim, phèo, và rau thơm.', 'https://example.com/images/dishes/chao_long.jpg', 18);
INSERT IGNORE INTO ingredients (name) VALUES ('Gạo tẻ'), ('Tim, gan, dồi heo'), ('Huyết heo'), ('Hành, rau thơm');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 18), (SELECT id FROM ingredients WHERE name = 'Gạo tẻ'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 18), (SELECT id FROM ingredients WHERE name = 'Tim, gan, dồi heo'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 18), (SELECT id FROM ingredients WHERE name = 'Huyết heo'), '200g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 18), 1, 'Lòng lợn làm sạch, luộc chín. Giữ lại nước luộc lòng để nấu cháo. Vớt lòng ra thái miếng vừa ăn.', 'https://example.com/images/steps/chao_long_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 18), 2, 'Rang gạo cho hơi vàng rồi cho vào nồi nước luộc lòng, hầm cho cháo nhừ. Có thể thêm huyết heo vào nấu cùng.', 'https://example.com/images/steps/chao_long_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 18), 3, 'Múc cháo ra tô, xếp các loại lòng đã thái lên trên. Rắc tiêu, hành, rau thơm. Ăn nóng kèm quẩy và nước mắm ớt.', 'https://example.com/images/steps/chao_long_step3.jpg');

-- ========== 19. Cơm Tấm ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Cơm Tấm', 'Món ăn đặc trưng của Sài Gòn, gồm cơm nấu từ hạt gạo tấm, ăn kèm sườn nướng, bì, chả trứng, trứng ốp la, và chan nước mắm chua ngọt.', 'https://example.com/images/dishes/com_tam.jpg', 19);
INSERT IGNORE INTO ingredients (name) VALUES ('Gạo tấm'), ('Sườn cốt lết'), ('Bì heo'), ('Chả trứng');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 19), (SELECT id FROM ingredients WHERE name = 'Gạo tấm'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 19), (SELECT id FROM ingredients WHERE name = 'Sườn cốt lết'), '4 miếng'),
    ((SELECT id FROM dishes WHERE class_id = 19), (SELECT id FROM ingredients WHERE name = 'Bì heo'), '100g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 19), 1, 'Nấu cơm tấm. Sườn cốt lết ướp sả, tỏi, mật ong, nước mắm rồi đem nướng chín vàng.', 'https://example.com/images/steps/com_tam_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 19), 2, 'Chuẩn bị chả trứng hấp, bì heo trộn thính. Pha nước mắm chua ngọt để chan.', 'https://example.com/images/steps/com_tam_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 19), 3, 'Xới cơm tấm ra đĩa, đặt sườn, bì, chả lên cạnh. Có thể thêm trứng ốp la. Chan nước mắm, mỡ hành và ăn kèm đồ chua.', 'https://example.com/images/steps/com_tam_step3.jpg');

-- ========== 20. Gỏi Cuốn ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Gỏi Cuốn', 'Món khai vị tươi mát gồm bún, tôm, thịt luộc, rau thơm, hẹ được cuốn trong bánh tráng. Chấm với tương đen hoặc nước mắm chua ngọt.', 'https://example.com/images/dishes/goi_cuon.jpg', 20);
INSERT IGNORE INTO ingredients (name) VALUES ('Bún tươi'), ('Hẹ'), ('Xà lách');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 20), (SELECT id FROM ingredients WHERE name = 'Bánh tráng'), '1 xấp'),
    ((SELECT id FROM dishes WHERE class_id = 20), (SELECT id FROM ingredients WHERE name = 'Tôm'), '300g'),
    ((SELECT id FROM dishes WHERE class_id = 20), (SELECT id FROM ingredients WHERE name = 'Thịt ba chỉ'), '300g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 20), 1, 'Luộc chín thịt ba chỉ và tôm. Thịt thái lát mỏng, tôm bóc vỏ, chẻ đôi.', 'https://example.com/images/steps/goi_cuon_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 20), 2, 'Nhúng bánh tráng vào nước cho mềm. Trải bánh tráng ra, lần lượt xếp xà lách, rau thơm, bún, thịt, và tôm lên trên. Đặt một cọng hẹ dọc theo cuốn sao cho dư ra ngoài.', 'https://example.com/images/steps/goi_cuon_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 20), 3, 'Cuốn chặt tay. Ăn kèm với nước chấm tương đen nấu cùng gan heo xay, hoặc nước mắm chua ngọt.', 'https://example.com/images/steps/goi_cuon_step3.jpg');

-- ========== 21. Mì Quảng ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Mì Quảng', 'Đặc sản Quảng Nam - Đà Nẵng, sợi mì to, dẹt, màu vàng, ăn với rất ít nước dùng đậm đà, nhân gồm tôm, thịt, trứng, và được rắc đậu phộng rang, bánh tráng nướng.', 'https://example.com/images/dishes/mi_quang.jpg', 21);
INSERT IGNORE INTO ingredients (name) VALUES ('Sợi mì Quảng'), ('Thịt gà hoặc heo'), ('Bánh tráng nướng'), ('Đậu phộng rang');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 21), (SELECT id FROM ingredients WHERE name = 'Sợi mì Quảng'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 21), (SELECT id FROM ingredients WHERE name = 'Thịt gà hoặc heo'), '400g'),
    ((SELECT id FROM dishes WHERE class_id = 21), (SELECT id FROM ingredients WHERE name = 'Tôm'), '200g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 21), 1, 'Rim tôm và thịt với gia vị (nghệ, nước mắm, hành tỏi) cho thấm và ra nước dùng đậm đà.', 'https://example.com/images/steps/mi_quang_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 21), 2, 'Luộc trứng cút hoặc trứng gà. Chuẩn bị rau sống ăn kèm (cải con, bắp chuối bào...).', 'https://example.com/images/steps/mi_quang_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 21), 3, 'Cho rau sống và mì vào tô. Chan một ít nước dùng (chỉ xâm xấp mặt mì), xếp thịt, tôm, trứng lên trên. Rắc đậu phộng, thêm bánh tráng nướng bóp vụn.', 'https://example.com/images/steps/mi_quang_step3.jpg');

-- ========== 22. Nem Chua ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Nem Chua', 'Món ăn làm từ thịt heo xay và bì lợn, được trộn với thính và gia vị, gói trong lá chuối và để lên men tự nhiên. Nem có vị chua, cay, giòn.', 'https://example.com/images/dishes/nem_chua.jpg', 22);
INSERT IGNORE INTO ingredients (name) VALUES ('Thịt nạc mông heo'), ('Bì heo'), ('Thính gạo'), ('Lá ổi hoặc lá sung');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 22), (SELECT id FROM ingredients WHERE name = 'Thịt nạc mông heo'), '1kg'),
    ((SELECT id FROM dishes WHERE class_id = 22), (SELECT id FROM ingredients WHERE name = 'Bì heo'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 22), (SELECT id FROM ingredients WHERE name = 'Thính gạo'), '50g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 22), 1, 'Thịt heo xay nhuyễn. Bì heo luộc chín, thái sợi thật mỏng.', 'https://example.com/images/steps/nem_chua_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 22), 2, 'Trộn đều thịt, bì, thính, tỏi, ớt, đường, muối, hạt nêm. Nhào kỹ cho hỗn hợp dẻo và quyện vào nhau.', 'https://example.com/images/steps/nem_chua_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 22), 3, 'Chia hỗn hợp thành các phần nhỏ, gói cùng lá ổi/sung, ớt, tỏi trong lá chuối thành hình vuông hoặc trụ. Để ở nơi thoáng mát 2-3 ngày cho nem lên men là có thể dùng được.', 'https://example.com/images/steps/nem_chua_step3.jpg');

-- ========== 23. Phở ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Phở', 'Món ăn quốc hồn quốc túy của Việt Nam, nổi tiếng với nước dùng trong, ngọt thanh hầm từ xương, bánh phở mềm, và thịt bò hoặc gà. Ăn kèm các loại rau thơm.', 'https://example.com/images/dishes/pho.jpg', 23);
INSERT IGNORE INTO ingredients (name) VALUES ('Bánh phở'), ('Thịt bò (thăn, nạm)'), ('Xương ống bò'), ('Hành tây'), ('Gừng'), ('Hồi'), ('Quế'), ('Thảo quả');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 23), (SELECT id FROM ingredients WHERE name = 'Bánh phở'), '1kg'),
    ((SELECT id FROM dishes WHERE class_id = 23), (SELECT id FROM ingredients WHERE name = 'Thịt bò (thăn, nạm)'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 23), (SELECT id FROM ingredients WHERE name = 'Xương ống bò'), '1.5kg');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 23), 1, 'Hầm xương bò trong nhiều giờ. Nướng thơm hành tây, gừng. Rang thơm hồi, quế, thảo quả rồi cho tất cả vào nồi nước dùng.', 'https://example.com/images/steps/pho_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 23), 2, 'Nêm nếm gia vị cho vừa ăn. Vớt bỏ các loại gia vị và giữ nước dùng trong.', 'https://example.com/images/steps/pho_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 23), 3, 'Trụng bánh phở, cho vào tô. Xếp thịt bò thái mỏng (tái hoặc chín) lên trên. Chan nước dùng đang sôi và ăn kèm rau thơm, chanh, ớt.', 'https://example.com/images/steps/pho_step3.jpg');

-- ========== 24. Xôi Xéo ==========
INSERT INTO dishes (name, description, image_url, class_id) VALUES ('Xôi Xéo', 'Món xôi ăn sáng đặc trưng của Hà Nội. Xôi được đồ từ gạo nếp với bột nghệ, ăn kèm đỗ xanh giã nhuyễn, hành phi và chan một chút mỡ gà.', 'https://example.com/images/dishes/xoi_xeo.jpg', 24);
INSERT IGNORE INTO ingredients (name) VALUES ('Đậu xanh không vỏ'), ('Mỡ gà');
INSERT INTO dish_ingredients (dish_id, ingredient_id, quantity) VALUES
    ((SELECT id FROM dishes WHERE class_id = 24), (SELECT id FROM ingredients WHERE name = 'Gạo nếp'), '500g'),
    ((SELECT id FROM dishes WHERE class_id = 24), (SELECT id FROM ingredients WHERE name = 'Đậu xanh không vỏ'), '200g'),
    ((SELECT id FROM dishes WHERE class_id = 24), (SELECT id FROM ingredients WHERE name = 'Hành khô'), '100g');
INSERT INTO instructions (dish_id, step_number, description, image_url) VALUES
    ((SELECT id FROM dishes WHERE class_id = 24), 1, 'Gạo nếp ngâm với bột nghệ qua đêm cho có màu vàng đẹp. Đậu xanh ngâm mềm, hấp chín rồi giã nhuyễn, nắm thành nắm tròn.', 'https://example.com/images/steps/xoi_xeo_step1.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 24), 2, 'Đồ xôi cho chín dẻo. Phi hành khô cho vàng giòn.', 'https://example.com/images/steps/xoi_xeo_step2.jpg'),
    ((SELECT id FROM dishes WHERE class_id = 24), 3, 'Khi ăn, xới xôi ra bát hoặc lá sen, dùng dao mỏng xéo vài lát đậu xanh lên trên, rắc hành phi và rưới một ít mỡ gà nóng hổi.', 'https://example.com/images/steps/xoi_xeo_step3.jpg');