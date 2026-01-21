create database final;
use final;

--   tạo bảng Customers
create table Customers (
    Customer_ID char(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Phone_Number VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100),
    Join_Date DATE 
);


-- tạo bảng Insurance_Packages
create table Insurance_Packages (
    Package_ID CHAR(5) PRIMARY KEY,
    Package_Name VARCHAR(100) NOT NULL,
    Max_Limit DECIMAL(15,0) CHECK (Max_Limit > 0),
    Base_Premium DECIMAL(15,0) NOT NULL
);
-- tạo bảng Policies
create table Policies (
    Policy_ID CHAR(6) PRIMARY KEY,
    Customer_ID CHAR(5),
    Package_ID CHAR(5),
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Status VARCHAR(20) CHECK (Status IN ('Active','Expired','Cancelled')),
    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    FOREIGN KEY (Package_ID) REFERENCES Insurance_Packages(Package_ID)
);

-- tạo bảng claims
CREATE TABLE Claims (
    Claim_ID CHAR(6) PRIMARY KEY,
    Policy_ID CHAR(6),
    Claim_Date DATE NOT NULL,
    Claim_Amount DECIMAL(15,0) CHECK (Claim_Amount > 0),
    Status VARCHAR(20) CHECK (Status IN ('Pending','Approved','Rejected')),
    FOREIGN KEY (Policy_ID) REFERENCES Policies(Policy_ID)
);

-- tạo bảng Claim_Processing_Log
CREATE TABLE Claim_Processing_Log (
    Log_ID CHAR(5) PRIMARY KEY,
    Claim_ID CHAR(6),
    Action_Detail VARCHAR(255),
    Recorded_At DATETIME DEFAULT CURRENT_TIMESTAMP,
    Processor VARCHAR(50),
    FOREIGN KEY (Claim_ID) REFERENCES Claims(Claim_ID)
);


-- thêm dữ liệu mẫu vào bảng Customers
INSERT INTO Customers VALUES
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

-- thêm dữ liệu mẫu vào bảng Insurance_Packages
INSERT INTO Insurance_Packages VALUES
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);

-- thêm dữ liệu mẫu vào bảng Policies
INSERT INTO Policies VALUES
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');

-- thêm dữ liệu mẫu vào bảng Claims
INSERT INTO Claims VALUES
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');

-- thêm dữ liệu mẫu vào bảng Claim_Processing_Log
INSERT INTO Claim_Processing_Log VALUES
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');



-- Tăng phí bảo hiểm 15% nếu hạn mức > 500 triệu
UPDATE Insurance_Packages
SET Base_Premium = Base_Premium * 1.15
WHERE Max_Limit > 500000000;

-- Xóa log trước ngày 20/06/2025
DELETE FROM Claim_Processing_Log
WHERE Recorded_At < '2025-06-20';

-- Phần 2  truy vấn cơ bản

-- Câu 1  Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026.
SELECT * 
FROM Policies
WHERE Status = 'Active'AND YEAR(End_Date) = 2026;

-- Câu 2 Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây.
SELECT Full_Name, Email
FROM Customers
WHERE Full_Name LIKE '%Hoang%' AND YEAR(Join_Date) >= 2025;

-- Câu 3 Hiển thị top 3 yêu cầu bồi thường
SELECT *
FROM Claims
ORDER BY Claim_Amount DESC
LIMIT 3 OFFSET 1;

-- truy vấn nâng cao

-- Câu 1 Sử dụng JOIN để hiển thị: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có).
SELECT c.Full_Name, pck.Package_Name, p.Start_Date, cl.Claim_Amount
FROM Customers c
JOIN Policies p ON c.Customer_ID = p.Customer_ID
JOIN Insurance_Packages pck ON p.Package_ID = pck.Package_ID
LEFT JOIN Claims cl ON p.Policy_ID = cl.Policy_ID;



-- Câu 2  Thống kê tổng số tiền bồi thường đã chi trả ('Approved') cho từng khách hàng. Chỉ hiện những người có tổng chi trả > 50.000.000 VNĐ.
SELECT c.Full_Name, SUM(cl.Claim_Amount) AS Total_Paid
FROM Customers c
JOIN Policies p ON c.Customer_ID = p.Customer_ID
JOIN Claims cl ON p.Policy_ID = cl.Policy_ID
WHERE cl.Status = 'Approved'
GROUP BY c.Full_Name
HAVING Total_Paid > 50000000;

-- Câu 3 Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
SELECT pck.Package_Name, COUNT(*) AS Total_Customers
FROM Policies p
JOIN Insurance_Packages pck ON p.Package_ID = pck.Package_ID
GROUP BY pck.Package_Name
ORDER BY Total_Customers DESC
LIMIT 1;

-- PHẦN 4: INDEX VÀ VIEW

--  Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.

CREATE INDEX idx_policy_status_date
ON Policies (Status, Start_Date);

-- View tổng hợp khách hàng
CREATE VIEW vw_customer_summary AS
SELECT 
    c.Full_Name,
    COUNT(p.Policy_ID) AS Total_Policies,
    SUM(pck.Base_Premium) AS Total_Premium
FROM Customers c
LEFT JOIN Policies p ON c.Customer_ID = p.Customer_ID
LEFT JOIN Insurance_Packages pck ON p.Package_ID = pck.Package_ID
GROUP BY c.Full_Name;

-- PHẦN 5: TRIGGER
-- Trigger khi claim được duyệt
DELIMITER $$
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Approved' AND OLD.Status <> 'Approved' THEN
        INSERT INTO Claim_Processing_Log
        VALUES (UUID(), NEW.Claim_ID, 
                'Payment processed to customer',
                NOW(), 'System');
    END IF;
END$$
DELIMITER ;

-- Ngăn xóa hợp đồng đang Active
DELIMITER $$
CREATE TRIGGER trg_prevent_delete_active_policy
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
    IF OLD.Status = 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Không thể xóa hợp đồng đang Active';
    END IF;
END$$
DELIMITER ;
