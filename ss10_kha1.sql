-- Yêu cầu 1: Viết đầy đủ SQL tạo bảng, Function và Trigger

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price NUMERIC NOT NULL,
    -- Cột lưu thời gian sửa đổi cuối cùng
    last_modified TIMESTAMP WITHOUT TIME ZONE
);

-- 2. Viết Function update_last_modified()

CREATE OR REPLACE FUNCTION update_last_modified()
RETURNS TRIGGER AS $$
BEGIN
    -- Thiết lập giá trị của cột last_modified trên dòng dữ liệu MỚI (NEW)
    -- Giá trị là thời điểm hiện tại (NOW()), sử dụng time zone của phiên làm việc.
    NEW.last_modified = NOW();
    
    -- Trả về dòng dữ liệu MỚI (NEW) để quá trình UPDATE tiếp tục.
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 3. Tạo Trigger trg_update_last_modified

CREATE OR REPLACE TRIGGER trg_update_last_modified
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION update_last_modified();


-- Yêu cầu 2: Kiểm tra Trigger bằng cách UPDATE
--------------------------------------------------------------------------------

-- THỰC HÀNH: Chèn dữ liệu mẫu vào bảng products
RAISE NOTICE '--- BƯỚC 1: CHÈN DỮ LIỆU GỐC ---';
INSERT INTO products (name, price) VALUES
('Áo sơ mi trắng', 500.00),     -- ID 1
('Quần kaki', 750.00);          -- ID 2

-- Xem dữ liệu ban đầu: last_modified sẽ là NULL vì Trigger chỉ chạy khi UPDATE
SELECT id, name, price, last_modified FROM products WHERE id IN (1, 2);


-- THỰC HÀNH: Thử UPDATE giá sản phẩm (ID 1)
RAISE NOTICE '--- BƯỚC 2: CẬP NHẬT GIÁ SẢN PHẨM ID 1 ---';
-- Ghi lại thời điểm hiện tại (trước khi UPDATE) để so sánh
SELECT NOW() AS current_time_before_update;

UPDATE products
SET price = 550.00
WHERE id = 1;

-- Kiểm tra xem last_modified của ID 1 đã được cập nhật chưa
RAISE NOTICE '--- BƯỚC 3: KIỂM TRA SAU KHI CẬP NHẬT ID 1 ---';
SELECT id, name, price, last_modified FROM products WHERE id = 1;


-- THỰC HÀNH: Thử UPDATE hàng loạt (ID 2)
-- Giả sử thời gian đã trôi qua một chút
RAISE NOTICE '--- BƯỚC 4: CẬP NHẬT GIÁ SẢN PHẨM ID 2 ---';
UPDATE products
SET price = 800.00
WHERE id = 2;

-- Kiểm tra xem last_modified của ID 2 đã được cập nhật chưa
RAISE NOTICE '--- BƯỚC 5: KIỂM TRA SAU KHI CẬP NHẬT ID 2 ---';
SELECT id, name, price, last_modified FROM products WHERE id = 2;