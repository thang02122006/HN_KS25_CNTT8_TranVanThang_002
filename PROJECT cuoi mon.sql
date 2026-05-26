DROP DATABASE project;
CREATE DATABASE project;
USE project;

CREATE TABLE Customers(
	customer_id char(4) primary key,
    full_name varchar(100) not null,
    phone_number varchar(12) not null unique,
    email varchar(100) not null unique,
    join_date date default (current_date())
);
CREATE TABLE Insurance_Packages(
	package_id char(5) primary key,
    package_name varchar(100) not null unique,
    max_limit decimal(12,2) check (max_limit > 0),
    base_premium decimal(12,2) check (base_premium >0)
);
CREATE TABLE Policies(
	policy_id char(6) primary key,
    customer_id char(4),
    foreign key (customer_id) references Customers(customer_id),
    package_id char(5),
    foreign key (package_id) references Insurance_Packages(package_id),
    start_date date not null,
    end_date date not null ,
    status enum('Active' , 'Expired' , 'Canxelled') default 'Active'
);
CREATE TABLE Claims(
	claim_id char(6) primary key,
    policy_id char(6),
    foreign key (policy_id) references Policies(policy_id),
    claim_date date default (current_date()),
    claim_amount decimal(15,2) check (claim_amount > 0),
    status enum('Pending' , 'Approved' , 'Rejected') default 'Pending'
);
CREATE TABLE Claim_Processing_Log(
	log_id int primary key auto_increment,
    claim_id char(6),
    foreign key(claim_id) references Claims(claim_id),
    action_detail text not null,
    recorded_at datetime default (current_timestamp()) ,
    processor varchar(255) not null
);
INSERT INTO Customers(customer_id,full_name,phone_number,email,join_date)
VALUE ('C001' , 'Nguyen Hoang Long' , '0901112223' , 'long.nh@gmail.com' , '2024-01-15'),
	('C002' , 'Tran Thi kim Anh' , '0988877766' , 'anh.tk@yahoo.com' , '2024-03-10'),
    ('C003' , 'Le Hoang Nam' , '0903334445' , 'nam.lh@outlook.com' , '2025-05-20'),
    ('C004' , 'Pham Minh Duc' , '0355556667' , 'duc.pm@gmail.com' , '2025-08-12'),
    ('C005' , 'Hoang Thu Thao' , '0779998881' , 'thao.ht@gmail.com' , '2025-12-20');
INSERT INTO Insurance_Packages(package_id, package_name ,max_limit,base_premium)
VALUE ('PKG01' , 'Bảo hiểm sức khỏe Gold' , 500000000 , 5000000),
	('PKG02' , 'Bảo hiểm ô tô Liberty' , 1000000000 , 1500000),
    ('PKG03' , 'Bảo hiểm nhân thọ An Bình' , 2000000000 , 25000000),
    ('PKG04' , 'Bảo hiểm du lịch quốc tế' , 100000000 , 1000000),
    ('PKG05' , 'Bảo hiểm tai nạn 24/7' , 200000000 , 2500000);
INSERT INTO Policies(policy_id,customer_id,package_id, start_date ,end_date ,status)
VALUE('POL101' , 'C001' , 'PKG01' , '2024-01-15' , '2025-01-15' , 'Expired'),
('POL102' , 'C002' , 'PKG02' , '2024-03-10' , '2027-03-10' , 'Active'),
('POL103' , 'C003' , 'PKG03' , '2025-05-20' , '2035-05-20' , 'Active'),
('POL104' , 'C004' , 'PKG04' , '2025-08-12' , '2025-09-12' , 'Expired'),
('POL105' , 'C005' , 'PKG01' , '2026-01-01' , '2027-01-01' , 'Active');
INSERT INTO Claims(claim_id,policy_id ,claim_date,claim_amount,status)
VALUE ('CLM901' , 'POL102' , '2024-06-15' , 12000000 , 'Approved'),
	('CLM902' , 'POL103' , '2025-10-20' , 50000000 , 'Pending'),
    ('CLM903' , 'POL101' , '2024-11-05' , 5500000 , 'Approved'),
    ('CLM904' , 'POL105' , '2026-01-15' , 2000000 , 'Rejected'),
    ('CLM905' , 'POL102' , '2025-02-10' , 120000000 , 'Approved'),
    ('CLM906' , 'POL105' , '2026-06-01' , 680000000 , 'Pending');
INSERT INTO Claim_Processing_Log(claim_id,action_detail,recorded_at ,processor)
VALUE ('CLM901' , 'Đã nhận hồ sơ hiện trường' , '2024-06-15 09:00:00' , 'Admin_01'),
	('CLM901' , 'Chấp nhận bồi thường xe tai nạn' , '2024-06-20 14:30:00' , 'Admin_01'),
    ('CLM902' , 'Đang thẩm định hồ sơ bệnh án' , '2025-10-21 10:00:00' , 'Admin_02'),
    ('CLM903' , 'payment processed to customer' , '2024-11-06 10:00:00' , 'SYSTEM'),
    ('CLM904' , 'Từ chối do lỗi cố ý của khách hàng' , '2026-01-16 16:00:00' , 'Admin_03'),
    ('CLM905' , 'Đã thanh toán qua chuyển khoản' , '2025-02-15 08:30:00' , 'Accountant_01');
-- Câu 2:
UPDATE Insurance_Packages
SET base_premium = base_premium * 15 /100
WHERE max_limit > 500000000;
-- câu 3:
DELETE FROM Claim_Processing_Log 
WHERE recorded_at > '2025-06-17';

-- Phần 3:
-- Câu 1: 
SELECT p.policy_id , c.customer_id , i.end_date , ins.status
FROM Insurance_Packages i JOIN Policies p ON i.policy_id = p.policy
							JOIN Customers c ON i.customer_id = c.customer_id
WHERE i.status = 'Active' and i.end_date > '31-12-2026';
-- Câu 2:
SELECT full_name, email
FROM Customers
WHERE  full_name LIKE'%Hoang%' AND join_date > '2025-01-01';
-- Câu 3:
SELECT * FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 offset 1;
-- Phần 4:
-- câu 2:
SELECT * FROM Claims cl JOIN Policies p ON cl.policy_id = p.policy_id
INNER JOIN Customers c ON p.customer_id = c.customer_id
WHERE cl.status = 'Approved' AND cl.claim_amount > 50000000;

