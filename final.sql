CREATE DATABASE final_003;
USE final_003;

-- Phần 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
-- Tạo bảng Guests

CREATE TABLE Guests(
	guest_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    loyalty_points DECIMAL(10,2) DEFAULT 0 CHECK ( loyalty_points >= 0) 
);

-- Tạo bảng Guest_Profiles
CREATE TABLE Guest_Profiles(
	profile_id VARCHAR(5) PRIMARY KEY,
    guest_id INT NOT NULL,
    address VARCHAR(100) NOT NULL,
    birthday DATE NOT NULL,
    national_id VARCHAR(20) NOT NULL UNIQUE,
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id)
);

-- Tạo bảng Rooms
CREATE TABLE Rooms(
	room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_name VARCHAR(50) NOT NULL,
    room_type ENUM ('Standard', 'Deluxe', 'Suite'),
    price_per_night DECIMAL(10,2) CHECK(price_per_night > 0),
    room_status ENUM ('Available', 'Occupied', 'Maintenance')
);

-- Tạo bảng Bookings
CREATE TABLE Bookings(
	booking_id VARCHAR(5) PRIMARY KEY,
    guest_id INT NOT NULL,
    check_in_date DATETIME NOT NULL,
    check_out_date DATETIME NOT NULL,
    total_charge DECIMAL(10,2) CHECK (total_charge>0),
    booking_status ENUM('Pending', 'Completed', 'Cancelled'),
    room_id INT NOT NULL,
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

-- Tạo bảng Room_Log
CREATE TABLE Room_Log(
	log_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    action_type ENUM('Check-in', 'Check-out', 'Maintenance', 'Cancelled'),
    change_note VARCHAR(255) NOT NULL,
    logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

-- CHÈN DỮ LIỆU

INSERT INTO Guests VALUES 
(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', 150),
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', 0),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', 1000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', 20);

INSERT INTO Guest_Profiles VALUES
('101', 1, '123 Le Loi, Q1, HCM', '1990-5-15', '12345'), 
('102', 2, '456 Nguyen Hue, Q1, HCM', '1985-10-20', '23456'), 
('103', 3, '789 Phan Chu Trinh, Da Nang', '1995-12-1', '34567'), 
('104', 4, '101 Hoang Hoa Tham, Ha Noi', '1988-3-25', '45678'), 
('105', 5, '202 Tran Hung Dao, Can Tho', '2000-7-10', '56789');

INSERT INTO Rooms VALUES
(1, 'Room 101', 'Standard', 100000, 'Available'),
(2, 'Room 202', 'Deluxe', 5000000, 'Occupied'),
(3, 'Room 303', 'Suite', 300000, 'Available'),
(4, 'Room 104', 'Standard', 200000, 'Occupied'),
(5, 'Room 205', 'Deluxe', 2000000, 'Maintenance');

INSERT INTO Bookings VALUES
('1001', 1, '2023-11-15 10:30', '2023-11-18 12:00', 300000, 'Completed', 1),
('1002', 2, '2023-12-1 14:20', '2023-12-4 12:00', 20000000, 'Completed', 2),
('1003', 1, '2021-1-10 9:15', '2021-1-11 12:00', 5000000, 'Pending', 2),
('1004', 3, '2023-5-20 16:45', '2023-5-22 12:00', 900000, 'Cancelled', 3),
('1005', 4, '2024-1-18 11:00', '2024-1-20 12:00', 8000000, 'Completed', 4);

INSERT INTO Room_Log VALUES 
(1, 1, 'Check-in', 'Guest checked in', '2023-10-1 8:00'),
(2, 1, 'Check-out', 'Guest checked out', '2023-11-15 10:35'),
(3, 4, 'Maintenance', 'Room reported as damaged', '2023-11-20 15:00'),
(4, 2, 'Check-in', 'New guest arrival', '2023-11-25 9:00'),
(5, 3, 'Maintenance', 'Schedule maintenance', '2023-12-1 13:00');

-- Viết câu lệnh UPDATE cộng 200 điểm tích lũy cho các khách hàng có email là đuôi '@gmail.com'
UPDATE guests
SET loyalty_points = loyalty_points + 200
WHERE email LIKE '%@gmail.com';

-- Viết câu lệnh DELETE xóa các bản ghi trong Room_Log có logged_at trước ngày 10-11-2023
DELETE FROM Room_Log 
WHERE logged_at < '2023-11-10 00:00';

-- Phần 2: TRUY VẤN DỮ LIỆU CƠ BẢN 
-- Câu 1 (5đ): Lấy danh sách phòng (room_name, price_per_night, room_status) có giá thuê > 1.000.000 hoặc
-- room_status = 'Maintenance' hoặc room_type = 'Suite'
SELECT room_name, price_per_night, room_status
FROM Rooms
WHERE price_per_night > 1000000 OR room_status = 'Maintenance' OR room_type = 'Suite';

-- Câu 2 (5đ): Lấy thông tin khách (full_name, email) có email thuộc domain '@gmail.com' và loyalty_points nằm trong khoảng từ 50 đến 300.
SELECT full_name, email
FROM Guests
WHERE email LIKE '%@gmail.com%' AND loyalty_points BETWEEN 50 AND 300;

-- Câu 3 (5đ): Hiển thị 3 booking có total_charge cao nhất, sắp xếp giảm dần, và bỏ qua booking cao nhất (chỉ lấy từ booking thứ 2 → thứ 4). Yêu cầu dùng LIMIT + OFFSET
SELECT booking_id, booking_id, check_in_date, check_out_date, total_charge, booking_status, room_id
FROM Bookings
ORDER BY total_charge DESC
LIMIT 3 OFFSET 1;

-- Phần 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1 (6đ): Viết câu lệnh truy vấn lấy ra các thông tin lịch đặt phòng gồm :full_name, national_id, booking_id, check_in_date, total_charge
SELECT g.full_name, gp.national_id, b.booking_id, b.check_in_date, b.total_charge
FROM Bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN guest_profiles gp ON g.guest_id = gp.guest_id;

-- Câu 2 (7đ): Tính tổng số tiền thanh toán của mỗi khách. Chỉ hiển thị các khách có tổng chi tiêu của booking đã hoàn thành > 20.000.000 VNĐ
SELECT g.full_name, SUM(b.total_charge) AS total
FROM Guests g
JOIN Bookings b
ON g.guest_id = b.guest_id
GROUP BY g.full_name 
HAVING total > 20000000;

-- Câu 3 (7đ): Tìm thông tin phòng có price_per_night cao nhất trong danh sách các phòng đã từng xuất hiện trong booking thành công.
SELECT room_id, room_name, room_type, price_per_night, room_status
FROM Rooms
WHERE price_per_night IN (SELECT * FROM Bookings WHERE booking_status = 'Completed');

-- PHẦN 4: INDEX VÀ VIEW 
-- Câu 1 (5đ): Tạo Composite Index tên idx_booking_status_cgh trên bảng Bookings gồm 2 cột:
-- booking_status
-- check_in_date
CREATE INDEX idx_booking_status_cgh
ON Bookings(booking_status, check_in_date);

-- Câu 2 (5đ): Tạo View vw_guest_booking_stats hiển thị:
-- Guest Name
-- Tổng số booking đã đặt
-- Tổng số tiền đã thanh toán (chỉ lấy booking không bị hủy)
CREATE VIEW vw_guest_booking_stats AS
SELECT g.full_name, COUNT(b.booking_id) AS total_booking, SUM(b.total_charge) AS sum_total_change
FROM Guests g
JOIN Bookings b
ON g.guest_id = b.guest_id
GROUP BY g.full_name, g.guest_id, b.total_charge
HAVING booking_status = 'Completed';

DROP VIEW vw_guest_booking_stats;
SELECT *FROM vw_guest_booking_stats;

-- PHẦN 5: TRIGGER
-- Câu 1 (5đ): Tạo trigger trg_after_update_booking_status. Khi một booking chuyển trạng thái sang 'Completed', tự động ghi vào Room_Log:
-- action_type = 'Check-out'
-- change_note = 'Booking Completed'
-- room_id lấy từ booking liên quan
-- logged_at = NOW()
DELIMITER //
CREATE TRIGGER trg_after_update_booking_status
AFTER UPDATE ON Bookings
FOR EACH ROW
BEGIN
	INSERT INTO room_log ( action_type, change_note, room_id, logged_at )
    VALUES ('Check-out', 'Booking Completed', old.room_id, now());
    
END //
DELIMITER ;

UPDATE bookings
SET booking_status = 'Completed'
WHERE booking_id = '1003';

SELECT * FROM trg_after_update_booking_status;
DROP TRIGGER trg_after_update_booking_status;

-- Câu 2 (5đ): Tạo trigger trg_update_loyalty_points trên bảng Bookings. Khi thêm booking mới với trạng thái 'Completed', tự động cộng loyalty_points cho khách:
-- Cứ mỗi 1.000.000 VNĐ → cộng 2 điểm.

DELIMITER // 
CREATE TRIGGER trg_update_loyalty_points
AFTER INSERT ON bookings
FOR EACH ROW 

BEGIN 
	UPDATE guests
    SET loyalty_points = loyalty_points + 2;
    
END //

DELIMITER ;

-- PHẦN 6: STORED PROCEDURE 
-- Câu 1 (7đ): Viết Procedure sp_get_room_status nhận vào room_id. Trả về message:
-- 'Phòng trống' nếu room_status = 'Available'
-- 'Đang có khách' nếu room_status = 'Occupied'
-- 'Bảo trì' nếu room_status = 'Maintenance'
DELIMITER //
CREATE PROCEDURE sp_get_room_status( 
	IN room_id int ) 
BEGIN
	IF room_status = 'Available'
		
    
    END IF;
END//

DELIMITER ;
