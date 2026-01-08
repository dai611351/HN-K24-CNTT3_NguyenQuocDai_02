DROP DATABASE IF EXISTS InsuranceDB;
CREATE DATABASE InsuranceDB;
USE InsuranceDB;

DROP TABLE IF EXISTS ClaimPayments;
DROP TABLE IF EXISTS Policies;
DROP TABLE IF EXISTS InsuranceAgents;
DROP TABLE IF EXISTS Customers;

CREATE TABLE Customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    address VARCHAR(200) NOT NULL
);

CREATE TABLE InsuranceAgents (
    agent_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL,
    years_of_experience INT CHECK (years_of_experience >= 0),
    commission_rate DECIMAL(5,2) CHECK (commission_rate >= 0)
);

CREATE TABLE Policies (
    policy_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(10),
    agent_id VARCHAR(10),
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    status ENUM('Active','Expired','Cancelled'),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (agent_id) REFERENCES InsuranceAgents(agent_id)
);

CREATE TABLE ClaimPayments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    policy_id INT,
    payment_method VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(15,2) CHECK (amount >= 0),
    FOREIGN KEY (policy_id) REFERENCES Policies(policy_id)
);

-- PHẦN 1: CHÈN DỮ LIỆU

-- Insert Customers
INSERT INTO Customers (customer_id, full_name, phone, address) VALUES
('C001', 'Nguyen Van An', '0912345678', 'Hanoi, Vietnam'),
('C002', 'Tran Thi Binh', '0923456789', 'Ho Chi Minh, Vietnam'),
('C003', 'Le Minh Chau', '0934567890', 'Da Nang, Vietnam'),
('C004', 'Pham Hoang Duc', '0945678901', 'Can Tho, Vietnam'),
('C005', 'Vu Thi Hoa', '0956789012', 'Hai Phong, Vietnam');

-- Insert InsuranceAgents
INSERT INTO InsuranceAgents (agent_id, full_name, region, years_of_experience, commission_rate) VALUES
('A001', 'Nguyen Van Minh', 'Mien Bac', 10, 5.50),
('A002', 'Tran Thi Lan', 'Mien Nam', 15, 7.00),
('A003', 'Le Hoang Nam', 'Mien Trung', 8, 4.50),
('A004', 'Pham Quang Huy', 'Mien Tay', 20, 8.00),
('A005', 'Vu Thi Mai', 'Mien Bac', 5, 3.50);

-- Insert Policies
INSERT INTO Policies (policy_id, customer_id, agent_id, start_date, end_date, status) VALUES
(1, 'C001', 'A001', '2024-01-01 08:00:00', '2025-01-01 08:00:00', 'Active'),
(2, 'C002', 'A002', '2024-02-01 09:30:00', '2025-02-01 09:30:00', 'Active'),
(3, 'C003', 'A003', '2023-03-02 10:00:00', '2024-03-02 10:00:00', 'Expired'),
(4, 'C004', 'A004', '2024-05-02 14:00:00', '2025-05-02 14:00:00', 'Active'),
(5, 'C005', 'A005', '2024-06-03 15:30:00', '2025-06-03 15:30:00', 'Active');

-- Insert ClaimPayments
INSERT INTO ClaimPayments (payment_id, policy_id, payment_method, payment_date, amount) VALUES
(1, 1, 'Bank Transfer', '2024-05-01 08:45:00', 5000000.00),
(2, 2, 'Bank Transfer', '2024-06-01 10:00:00', 7500000.00),
(3, 4, 'Cash', '2024-08-02 15:00:00', 2000000.00),
(4, 1, 'Bank Transfer', '2024-09-04 11:00:00', 3000000.00),
(5, 3, 'Credit Card', '2023-10-05 14:00:00', 1500000.00);

-- PHẦN 1: CẬP NHẬT & XÓA

-- 3. Cập nhật địa chỉ khách C002
UPDATE Customers
	SET address = 'District 1, Ho Chi Minh City'
	WHERE customer_id = 'C002';

-- 4. Tăng kinh nghiệm & hoa hồng agent A001
UPDATE InsuranceAgents
	SET years_of_experience = years_of_experience + 2,
		commission_rate = commission_rate + 1.5
	WHERE agent_id = 'A001';

-- 5. Xóa hợp đồng Cancelled và start_date < 2024-06-15
DELETE FROM Policies
	WHERE status = 'Cancelled'
	  AND start_date < '2024-06-15';

-- PHẦN 2: TRUY VẤN CƠ BẢN

-- 6. Nhân viên kinh nghiệm > 8 năm
SELECT agent_id, full_name, region
	FROM InsuranceAgents
	WHERE years_of_experience > 8;

-- 7. Khách hàng tên chứa "Nguyen"
SELECT c.customer_id, c.full_name, c.phone
	FROM Customers c
	WHERE full_name LIKE '%Nguyen%';

-- 8. Danh sách hợp đồng (giảm dần start_date)
SELECT policy_id, start_date, status
	FROM Policies
	ORDER BY start_date DESC;

-- 9. 3 chi trả đầu tiên 'Bank Transfer'
SELECT *
	FROM ClaimPayments
	WHERE payment_method = 'Bank Transfer'
	LIMIT 3;

-- 10. Lấy 3 bản ghi từ bản ghi thứ 3
SELECT agent_id, full_name
	FROM InsuranceAgents
	LIMIT 3 OFFSET 2;


-- PHẦN 3: TRUY VẤN NÂNG CAO

-- 11. Hợp đồng Active
SELECT p.policy_id, c.full_name AS customer_name, a.full_name AS agent_name, p.status
	FROM Policies p
	JOIN Customers c ON p.customer_id = c.customer_id
	JOIN InsuranceAgents a ON p.agent_id = a.agent_id
	WHERE p.status = 'Active';

-- 12. Liệt kê nhân viên & hợp đồng (kể cả không ký)
SELECT a.agent_id, a.full_name, p.policy_id
	FROM InsuranceAgents a
	LEFT JOIN Policies p ON a.agent_id = p.agent_id;

-- 13. Tổng bồi thường theo phương thức
SELECT payment_method, SUM(amount) AS Total_Payout
	FROM ClaimPayments
	GROUP BY payment_method;



-- 15. Nhân viên commission > trung bình
SELECT agent_id, full_name, commission_rate
	FROM InsuranceAgents
	WHERE commission_rate > (SELECT AVG(commission_rate) FROM InsuranceAgents);


-- 17. Thông tin chi trả đầy đủ
SELECT p.policy_id, c.full_name AS customer_name, a.full_name AS agent_name, cp.payment_method, cp.amount
	FROM ClaimPayments cp
		JOIN Policies p ON cp.policy_id = p.policy_id
			JOIN Customers c ON p.customer_id = c.customer_id
			JOIN InsuranceAgents a ON p.agent_id = a.agent_id;
