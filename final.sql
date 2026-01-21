-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU (25 ĐIỂM)
-- xóa nếu đã tồn tại db
drop database if exists  final_002;
-- tạo db
create database final_002 ;
-- sử dụng db
use final_002;

-- tạo bảng khách hàng
create table Customers(
	Customer_ID  varchar(5) primary key,
    Full_Name varchar(100) not null,
    Phone_Number varchar(20) not null unique,
    Email varchar(255) not null,
    Join_Date date default(current_date)
);

-- tạo bảng gói bảo hiểm
create table Insurance_Packages(
	Package_ID varchar(5) primary key,
    Package_Name varchar(50) not null,
    -- Hạn mức chi trả tối đa
    Max_Limit decimal(12,2) not null check (Max_Limit > 0),
    -- Phí bảo hiểm cơ bản
    Base_Premium decimal(12,2) not null check (Base_Premium > 0)
);

-- tạo bảng hợp đồng
create table Policies(
	Policy_ID varchar(10) primary key,
    Customer_ID varchar(5) not null,
    Package_ID varchar(5) not null,
    Start_Date date not null,
    End_Date date not null,
    Status enum('Active', 'Expired', 'Cancelled' ) default('Active'),
    
    --   - Tạo khoá ngoại giữa 2 bảng Customers và Policies.
    constraint fk_Policies_Customers foreign key(Customer_ID) references Customers(Customer_ID),
    --   - Tạo khoá ngoại giữa 2 bảng  Insurance_Packages và Policies
    constraint fk_Policies_Packages foreign key(Package_ID) references Insurance_Packages(Package_ID)
);

-- tạo bảng yêu cầu bồi thường
create table Claims(
	Claim_ID  varchar(10) primary key,
    Policy_ID varchar(10) not null,
    Claim_Date date not null,
    Claim_Amount decimal(12,2) not null check (Claim_Amount > 0),
    Status enum('Pending', 'Approved', 'Rejected' ) default('Pending'),
    
    --   - Tạo khoá ngoại giữa 2 bảng  Claims và Policies
    constraint fk_Claims_Policies foreign key(Policy_ID) references Policies(Policy_ID)
);

-- tạo bảng nhật ký
create table Claim_Processing_Log(
	Log_ID varchar(10) primary key,
	Claim_ID varchar(10) not null,
    Action_Detail varchar(255) not null,
    Recorded_At datetime default current_timestamp,
    Processor varchar(255),
    
     --   - Tạo khoá ngoại giữa 2 bảng  Claims và Claim_Processing_Log
    constraint fk_Logs_Claims foreign key(Claim_ID) references Claims(Claim_ID)
);

--   - Viết câu lệnh insert dữ liệu mẫu như dưới đây, tối thiểu 5 bản ghi mẫu cho mỗi bảng.
-- thêm dữ liệu vào bảng Customers
insert into Customers (Customer_ID, Full_Name, Phone_Number, Email, Join_Date) values 
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');

-- thêm dữ liệu vào bảng Insurance_Packages
insert into Insurance_Packages values 
('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);

-- thêm dữ liệu vào bảng Policies
insert into Policies values 
('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

-- thêm dữ liệu vào bảng Claims
insert into Claims values 
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

-- thêm dữ liệu vào bảng Claim_Processing_Log
insert into Claim_Processing_Log values 
('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30', 'Admin_01'),
('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00', 'Admin_03'),
('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30', 'Accountant_01');

--   - Viết câu lệnh tăng phí bảo hiểm cơ bản thêm 15% cho các gói bảo hiểm có hạn mức chi trả trên 500.000.000 VNĐ.
update Insurance_Packages 
set Base_Premium = Base_Premium * 1.15 
where Max_Limit > 500000000;

select * from Insurance_Packages;

--   - Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày 20/6/2025.
delete from Claim_Processing_Log
where Recorded_At < '2025-06-20';

select * from Claim_Processing_Log;

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)
--   - Câu 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026.
select * from Policies
where Status = 'Active' and End_Date like '2026%';

--   - Câu 2: Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây.
select Full_Name, Email from Customers c
join Policies p on p.Customer_ID = c.Customer_ID
where c.Full_Name like '%hoang%'  and p.Start_Date >= '2025-01-01';

--   - Câu 3: Hiển thị top 3 yêu cầu bồi thường (Claims) có số tiền được yêu cầu cao nhất, 
-- bỏ qua yêu cầu cao nhất (lấy từ vị trí số 2 đến số 4).
select * from Claims
order by Claim_Amount desc limit 3 offset 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
--   - Câu 1: Sử dụng JOIN để hiển thị: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có).
select c.Full_Name, ip.Package_Name, p.Start_Date, cl.Claim_Amount from Customers c 
join Policies p on p.Customer_ID = c.Customer_ID
join Insurance_Packages ip on ip.Package_ID = p.Package_ID
join Claims cl on cl.Policy_ID = p.Policy_ID;

--   - Câu 2: Thống kê tổng số tiền bồi thường đã chi trả ('Approved') cho từng khách hàng. 
-- Chỉ hiện những người có tổng chi trả > 50.000.000 VNĐ.
select c.Full_Name, sum(Claim_Amount) as `Tổng tiền bồi thường` from Claims cl
join Policies p on cl.Policy_ID = p.Policy_ID
join Customers c on p.Customer_ID = c.Customer_ID
where cl.Status = 'Approved'
group by  cl.Policy_ID
having sum(Claim_Amount) > 50000000;

--   - Câu 3: Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
select ip.Package_Name, count(p.Customer_ID) as `Số lượng đăng ký` from Insurance_Packages ip
join Policies p on p.Package_ID = ip.Package_ID
join Customers c on p.Customer_ID = c.Customer_ID
group by p.Package_ID 
order by count(p.Customer_ID) desc limit 1;

-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
--   - Câu 1: Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
create index idx_policy_status_date on Policies(Status, Start_Date);


--   - Câu 2: Tạo một View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, 
-- và Tổng phí bảo hiểm định kỳ họ phải trả.
create or replace view vw_customer_summary as 
select 
    c.Full_Name, 
    count(p.Policy_ID) as `Số lượng hợp đồng`, 
    sum(ip.Base_Premium) as `Tổng phí bảo hiểm`
from Customers c
left join Policies p on c.Customer_ID = p.Customer_ID
left join Insurance_Packages ip on p.Package_ID = ip.Package_ID
group by c.Customer_ID, c.Full_Name;

select * from vw_customer_summary;

-- PHẦN 5: TRIGGER (10 ĐIỂM)
--   - Câu 1: Viết Trigger trg_after_claim_approved. Khi một yêu cầu bồi thường chuyển trạng thái sang 'Approved', 
-- tự động thêm một dòng vào Claim_Processing_Log với nội dung 'Payment processed to customer'.
delimiter //
create trigger trg_after_claim_approved
after update on Claims
for each row
begin
    if new.Status = 'Approved' and (old.Status != 'Approved') then
        insert into Claim_Processing_Log (Log_ID, Claim_ID, Action_Detail, Recorded_At, Processor)
        values (
            'L009',
            new.Claim_ID, 
            'Payment processed to customer', 
            now(), 
            'Admin_01'
        );
    end if;
end //
delimiter ;

--   - Câu 2: Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'.
delimiter //
create trigger trigger_before_delete_policies
before delete on Policies
for each row
begin
    if old.Status = 'Active' then
        signal sqlstate '45000' 
        set message_text = 'Không xóa được hợp đồng có trạng thái Active';
    end if;
end //
delimiter ;
select * from Policies;
delete from Policies where Policy_ID = 'POL102';

-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)
--   - Câu 1: Viết Procedure sp_check_claim_limit nhận vào Mã yêu cầu bồi thường. Trả về tham số OUT message:
--     - 'Exceeded' nếu Số tiền yêu cầu > Hạn mức chi trả của gói bảo hiểm tương ứng.
--     - 'Valid' nếu Số tiền yêu cầu <= Hạn mức chi trả.
delimiter //
create procedure sp_check_claim_limit( cl_Claim_ID varchar(10), out message varchar(100) )
begin
    declare cl_Claim_Amount decimal(12,2);
    declare ip_Max_Limit decimal(12,2);
    set cl_Claim_Amount = (select Claim_Amount from Claims where Claim_ID = cl_Claim_ID);
    set ip_Max_Limit = (select Max_Limit from Insurance_Packages ip
							join Policies p on p.Package_ID = ip.Package_ID
							join Claims cl on cl.Policy_ID = p.Policy_ID 
							where cl.Claim_ID = cl_Claim_ID);
    if cl_Claim_Amount > ip_Max_Limit then
		set message = 'Exceeded';
	else 
		set message = 'Valid';
	end if;
end //
delimiter ;

call sp_check_claim_limit('CLM905', @mess);
select @mess

--   - Câu 2: Viết Procedure sp_cancel_policy để hủy một hợp đồng:
--     - Bắt đầu giao dịch (Transaction).
--     - Cập nhật trạng thái hợp đồng thành 'Cancelled'.
--     - Ghi log vào Claim_Processing_Log lý do 'Customer requested cancellation'.
--     - COMMIT nếu thành công, ROLLBACK nếu có lỗi xảy ra.
delimiter //
create procedure sp_cancel_policy( p_Policy_ID varchar(10) )
begin
    declare v_Claim_ID varchar(10);
    
    declare exit handler for sqlexception
    begin
        rollback;
    end;
    start transaction;
        update Policies 
        set Status = 'Cancelled' 
        where Policy_ID = p_Policy_ID;

        select Claim_ID into v_Claim_ID 
        from Claims 
        where Policy_ID = p_Policy_ID 
        limit 1;

        if v_Claim_ID is not null then
            insert into Claim_Processing_Log (Log_ID, Claim_ID, Action_Detail, Recorded_At, Processor)
            values ('L011', v_Claim_ID, 'Customer requested cancellation', now(), 'Admin_01');
        end if;
    commit;
end //
delimiter ;
call sp_cancel_policy(POL103);