-- 1. Bảo vệ quan điểm: Tại sao NOT EXISTS thắng?
-- Cơ chế "Short-circuit" (Dừng sớm)
-- NOT EXISTS: Hoạt động theo cơ chế kiểm tra sự tồn tại. Ngay khi quét bảng Payments và tìm thấy ít nhất một dòng khớp với student_id, nó sẽ lập tức dừng việc tìm kiếm cho học viên đó và trả về FALSE. Nó không quan tâm bảng Payments còn bao nhiêu dòng phía sau.

-- NOT IN: Ngược lại, thường phải quét và thu thập toàn bộ danh sách student_id từ bảng Payments rồi mới so sánh.

-- Vấn đề với giá trị NULL
-- NOT IN sẽ trả về kết quả rỗng (không có dữ liệu) nếu tập hợp con chứa bất kỳ giá trị NULL nào. Điều này khiến nó trở nên nguy hiểm nếu dữ liệu không sạch.

-- NOT EXISTS sử dụng logic ba trị (True/False/Unknown) ổn định hơn và luôn được tối ưu hóa tốt hơn bởi trình quản lý database (Query Optimizer) trong các truy vấn lồng tương quan.

-- Kết luận: Với 5 triệu học viên, NOT EXISTS giúp giảm tải I/O và CPU cực lớn nhờ việc "dừng sớm" ngay khi thỏa mãn điều kiện.

-- 2. Thực thi:

CREATE DATABASE IF NOT EXISTS HomeWork03_Session07_db;
USE HomeWork03_Session07_db;

CREATE TABLE Students (
    student_id INT PRIMARY KEY,
    email VARCHAR(255),
    full_name NVARCHAR(100)
);

CREATE TABLE Payments (
    payment_id INT PRIMARY KEY,
    student_id INT,
    amount DECIMAL(18, 2),
    payment_date DATE
);

INSERT INTO Students (student_id, email, full_name) VALUES 
(1, 'active@gmail.com', N'Học viên Chăm chỉ'),
(2, 'sleeping@gmail.com', N'Học viên Ngủ đông 1'),
(3, 'dreaming@gmail.com', N'Học viên Ngủ đông 2');

-- Chỉ chèn giao dịch cho học viên 1 trong năm 2024
INSERT INTO Payments (payment_id, student_id, amount, payment_date) VALUES 
(101, 1, 500000, '2024-01-15'),
(102, 2, 200000, '2023-12-20'); -- Học viên 2 mua nhưng không phải năm 2024

SELECT s.email
FROM Students s
WHERE NOT EXISTS (
    SELECT 1 
    FROM Payments p 
    WHERE p.student_id = s.student_id 
    AND p.payment_date >= '2024-01-01' 
    AND p.payment_date <= '2024-12-31'
);