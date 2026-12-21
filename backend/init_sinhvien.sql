-- Tạo database QuanLySinhVien (nếu chưa tồn tại)
IF DB_ID('QuanLySinhVien') IS NULL
BEGIN
    CREATE DATABASE QuanLySinhVien;
END
GO

USE QuanLySinhVien;
GO

-- Tạo bảng SinhVien (nếu chưa tồn tại)
IF OBJECT_ID('dbo.SinhVien', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.SinhVien (
        MaSV VARCHAR(20) PRIMARY KEY,
        HoTen NVARCHAR(100) NOT NULL,
        NgaySinh DATE NOT NULL,
        GioiTinh NVARCHAR(10) NOT NULL,
        Lop NVARCHAR(50) NOT NULL,
        Nganh NVARCHAR(100) NOT NULL,
        Email VARCHAR(100) NOT NULL,
        SoDienThoai VARCHAR(15) NOT NULL,
        GPA DECIMAL(3, 2) NOT NULL CHECK (GPA >= 0 AND GPA <= 4.0)
    );
END
GO

-- Thêm dữ liệu mẫu (chỉ thêm nếu bảng đang trống)
IF NOT EXISTS (SELECT 1 FROM dbo.SinhVien)
BEGIN
    INSERT INTO dbo.SinhVien (MaSV, HoTen, NgaySinh, GioiTinh, Lop, Nganh, Email, SoDienThoai, GPA)
    VALUES
        ('2386400007', N'Phạm Nguyễn Quốc Bình', '2005-03-15', N'Nam', '23DTH1A', N'Công nghệ thông tin', 'binh.pnq@sv.edu.vn', '0901234567', 3.65),
        ('2386400012', N'Nguyễn Thị Minh Anh', '2005-07-22', N'Nữ', '23DTH1A', N'Công nghệ thông tin', 'anh.ntm@sv.edu.vn', '0902345678', 3.82),
        ('2386400025', N'Trần Hoàng Nam', '2005-01-10', N'Nam', '23DTH1B', N'Kỹ thuật phần mềm', 'nam.th@sv.edu.vn', '0903456789', 3.40),
        ('2386400038', N'Lê Thu Hương', '2005-11-05', N'Nữ', '23DTH1B', N'Hệ thống thông tin', 'huong.lt@sv.edu.vn', '0904567890', 3.90),
        ('2386400049', N'Võ Đức Mạnh', '2005-05-19', N'Nam', '23DTH1C', N'Khoa học dữ liệu', 'manh.vd@sv.edu.vn', '0905678901', 3.25),
        ('2386400061', N'Đặng Ngọc Bảo Trân', '2005-09-28', N'Nữ', '23DTH1C', N'Trí tuệ nhân tạo', 'tran.dnb@sv.edu.vn', '0906789012', 3.74);
END
GO

-- Kiểm tra dữ liệu
SELECT MaSV, HoTen, NgaySinh, GioiTinh, Lop, Nganh, Email, SoDienThoai, GPA
FROM dbo.SinhVien
ORDER BY MaSV;
GO
