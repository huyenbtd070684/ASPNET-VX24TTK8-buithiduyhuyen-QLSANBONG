/* =====================================================================
   ĐỒ ÁN CHUYÊN ĐỀ ASP.NET - WEBSITE QUẢN LÝ SÂN BÓNG ĐÁ MINI (GREENFIELD)
   Script tạo cơ sở dữ liệu QLSanBong: bảng, ràng buộc, thủ tục, dữ liệu mẫu
   SVTH: Bùi Thị Duy Huyên - MSSV 470124178 - Lớp VX24TTK8
   Cách chạy: mở file trong SQL Server Management Studio (SSMS) -> bấm Execute (F5)
   ===================================================================== */
USE master;
GO
IF DB_ID(N'QLSanBong') IS NOT NULL
BEGIN
    ALTER DATABASE QLSanBong SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLSanBong;
END
GO
CREATE DATABASE QLSanBong COLLATE Vietnamese_CI_AS;
GO
USE QLSanBong;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ============================ 1. TẠO BẢNG ============================ */
CREATE TABLE NguoiDung (
    MaND        INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap VARCHAR(50)   NOT NULL UNIQUE,
    MatKhau     VARCHAR(64)   NOT NULL,                -- SHA-256 dạng hex
    HoTen       NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15)   NOT NULL,
    Email       VARCHAR(100)  NULL,
    VaiTro      NVARCHAR(20)  NOT NULL DEFAULT N'KhachHang'
                CHECK (VaiTro IN (N'Admin', N'KhachHang')),
    TrangThai   BIT NOT NULL DEFAULT 1,                -- 1: hoạt động, 0: bị khóa
    NgayTao     DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE LoaiSan (
    MaLoai  INT IDENTITY(1,1) PRIMARY KEY,
    TenLoai NVARCHAR(50) NOT NULL UNIQUE,
    SoNguoi INT NOT NULL CHECK (SoNguoi > 0),
    MoTa    NVARCHAR(255) NULL
);

CREATE TABLE San (
    MaSan     INT IDENTITY(1,1) PRIMARY KEY,
    TenSan    NVARCHAR(100) NOT NULL UNIQUE,
    MaLoai    INT NOT NULL REFERENCES LoaiSan(MaLoai),
    MoTa      NVARCHAR(500) NULL,
    HinhAnh   VARCHAR(200) NULL,
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Hoạt động'
              CHECK (TrangThai IN (N'Hoạt động', N'Bảo trì'))
);

CREATE TABLE KhungGio (
    MaKhungGio INT IDENTITY(1,1) PRIMARY KEY,
    GioBatDau  TIME(0) NOT NULL,
    GioKetThuc TIME(0) NOT NULL,
    CONSTRAINT CK_KhungGio CHECK (GioKetThuc > GioBatDau)
);

CREATE TABLE BangGia (
    MaBangGia  INT IDENTITY(1,1) PRIMARY KEY,
    MaLoai     INT NOT NULL REFERENCES LoaiSan(MaLoai),
    MaKhungGio INT NOT NULL REFERENCES KhungGio(MaKhungGio),
    LoaiNgay   NVARCHAR(20) NOT NULL CHECK (LoaiNgay IN (N'Ngày thường', N'Cuối tuần')),
    DonGia     DECIMAL(12,0) NOT NULL CHECK (DonGia > 0),
    CONSTRAINT UQ_BangGia UNIQUE (MaLoai, MaKhungGio, LoaiNgay)
);

CREATE TABLE DatSan (
    MaDatSan   INT IDENTITY(1,1) PRIMARY KEY,
    MaND       INT NOT NULL REFERENCES NguoiDung(MaND),
    MaSan      INT NOT NULL REFERENCES San(MaSan),
    MaKhungGio INT NOT NULL REFERENCES KhungGio(MaKhungGio),
    NgayDa     DATE NOT NULL,
    TongTien   DECIMAL(12,0) NOT NULL CHECK (TongTien >= 0),
    TrangThai  NVARCHAR(20) NOT NULL DEFAULT N'Chờ xác nhận'
               CHECK (TrangThai IN (N'Chờ xác nhận', N'Đã xác nhận', N'Hoàn thành', N'Đã hủy')),
    GhiChu     NVARCHAR(255) NULL,
    NgayDat    DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE ThanhToan (
    MaThanhToan   INT IDENTITY(1,1) PRIMARY KEY,
    MaDatSan      INT NOT NULL UNIQUE REFERENCES DatSan(MaDatSan),
    SoTien        DECIMAL(12,0) NOT NULL CHECK (SoTien > 0),
    PhuongThuc    NVARCHAR(20) NOT NULL CHECK (PhuongThuc IN (N'Tiền mặt', N'Chuyển khoản')),
    NgayThanhToan DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* RB1: không có 2 đơn còn hiệu lực trùng sân - ngày - khung giờ */
CREATE UNIQUE INDEX UX_DatSan_KhongTrung
    ON DatSan (MaSan, NgayDa, MaKhungGio)
    WHERE TrangThai <> N'Đã hủy';
GO

/* ========================== 2. THỦ TỤC LƯU TRỮ ======================== */
-- 2.1 Đặt sân: kiểm tra hợp lệ, chống trùng lịch, tính tiền theo bảng giá
CREATE PROCEDURE sp_DatSan
    @MaND INT, @MaSan INT, @MaKhungGio INT, @NgayDa DATE,
    @GhiChu NVARCHAR(255) = NULL, @MaDatSan INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET DATEFIRST 1;      -- thứ Hai là ngày đầu tuần
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE MaND = @MaND AND TrangThai = 1)
            THROW 50001, N'Tài khoản không hợp lệ hoặc đã bị khóa.', 1;
        IF @NgayDa < CAST(GETDATE() AS DATE)
            THROW 50002, N'Không thể đặt sân cho ngày đã qua.', 1;
        IF NOT EXISTS (SELECT 1 FROM San WHERE MaSan = @MaSan AND TrangThai = N'Hoạt động')
            THROW 50003, N'Sân không tồn tại hoặc đang bảo trì.', 1;
        IF EXISTS (SELECT 1 FROM DatSan WITH (UPDLOCK, HOLDLOCK)
                   WHERE MaSan = @MaSan AND NgayDa = @NgayDa
                     AND MaKhungGio = @MaKhungGio AND TrangThai <> N'Đã hủy')
            THROW 50004, N'Khung giờ này đã có người đặt.', 1;

        DECLARE @LoaiNgay NVARCHAR(20) =
            CASE WHEN DATEPART(WEEKDAY, @NgayDa) >= 6 THEN N'Cuối tuần' ELSE N'Ngày thường' END;
        DECLARE @DonGia DECIMAL(12,0);
        SELECT @DonGia = bg.DonGia
        FROM BangGia bg JOIN San s ON s.MaLoai = bg.MaLoai
        WHERE s.MaSan = @MaSan AND bg.MaKhungGio = @MaKhungGio AND bg.LoaiNgay = @LoaiNgay;
        IF @DonGia IS NULL
            THROW 50005, N'Chưa có bảng giá cho khung giờ này.', 1;

        INSERT INTO DatSan (MaND, MaSan, MaKhungGio, NgayDa, TongTien, GhiChu)
        VALUES (@MaND, @MaSan, @MaKhungGio, @NgayDa, @DonGia, @GhiChu);
        SET @MaDatSan = SCOPE_IDENTITY();
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 2.2 Khách hủy đơn: chỉ đơn của mình, chưa hoàn thành, trước giờ đá ít nhất 2 giờ
CREATE PROCEDURE sp_HuyDatSan @MaDatSan INT, @MaND INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE ds SET TrangThai = N'Đã hủy'
    FROM DatSan ds JOIN KhungGio kg ON kg.MaKhungGio = ds.MaKhungGio
    WHERE ds.MaDatSan = @MaDatSan AND ds.MaND = @MaND
      AND ds.TrangThai IN (N'Chờ xác nhận', N'Đã xác nhận')
      AND DATEADD(MINUTE, DATEDIFF(MINUTE, CAST('00:00' AS TIME), kg.GioBatDau),
                  CAST(ds.NgayDa AS DATETIME)) >= DATEADD(HOUR, 2, GETDATE());
    IF @@ROWCOUNT = 0
        THROW 50006, N'Không thể hủy: đơn đã hoàn thành, đã hủy hoặc còn dưới 2 giờ đến giờ đá.', 1;
END
GO

-- 2.3 Quản trị xác nhận thanh toán: thêm ThanhToan, chuyển đơn sang Hoàn thành
CREATE PROCEDURE sp_XacNhanThanhToan @MaDatSan INT, @PhuongThuc NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @TongTien DECIMAL(12,0);
        SELECT @TongTien = TongTien FROM DatSan WITH (UPDLOCK)
        WHERE MaDatSan = @MaDatSan AND TrangThai = N'Đã xác nhận';
        IF @TongTien IS NULL
            THROW 50007, N'Chỉ đơn ở trạng thái "Đã xác nhận" mới được thanh toán.', 1;
        INSERT INTO ThanhToan (MaDatSan, SoTien, PhuongThuc) VALUES (@MaDatSan, @TongTien, @PhuongThuc);
        UPDATE DatSan SET TrangThai = N'Hoàn thành' WHERE MaDatSan = @MaDatSan;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 2.4 Thống kê doanh thu theo tháng
CREATE PROCEDURE sp_ThongKeDoanhThu @TuNgay DATE, @DenNgay DATE, @MaLoai INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT YEAR(ds.NgayDa) AS Nam, MONTH(ds.NgayDa) AS Thang,
           COUNT(*) AS SoTran, SUM(tt.SoTien) AS DoanhThu
    FROM DatSan ds
    JOIN ThanhToan tt ON tt.MaDatSan = ds.MaDatSan
    JOIN San s        ON s.MaSan = ds.MaSan
    WHERE ds.TrangThai = N'Hoàn thành' AND ds.NgayDa BETWEEN @TuNgay AND @DenNgay
      AND (@MaLoai IS NULL OR s.MaLoai = @MaLoai)
    GROUP BY YEAR(ds.NgayDa), MONTH(ds.NgayDa)
    ORDER BY Nam, Thang;
END
GO

-- 2.5 Thống kê doanh thu theo sân
CREATE PROCEDURE sp_ThongKeTheoSan @TuNgay DATE, @DenNgay DATE, @MaLoai INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.TenSan, ls.TenLoai, COUNT(ds.MaDatSan) AS SoTran, ISNULL(SUM(tt.SoTien), 0) AS DoanhThu
    FROM San s
    JOIN LoaiSan ls ON ls.MaLoai = s.MaLoai
    LEFT JOIN DatSan ds ON ds.MaSan = s.MaSan AND ds.TrangThai = N'Hoàn thành'
                       AND ds.NgayDa BETWEEN @TuNgay AND @DenNgay
    LEFT JOIN ThanhToan tt ON tt.MaDatSan = ds.MaDatSan
    WHERE (@MaLoai IS NULL OR s.MaLoai = @MaLoai)
    GROUP BY s.TenSan, ls.TenLoai
    ORDER BY DoanhThu DESC;
END
GO

/* ============================ 3. DỮ LIỆU MẪU =========================== */
-- Mật khẩu mẫu của tất cả tài khoản là 123456 (đã băm SHA-256)
DECLARE @mk VARCHAR(64) = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92';
INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, SoDienThoai, Email, VaiTro, TrangThai) VALUES
('admin',       @mk, N'Quản trị hệ thống', '0909123456', 'admin@greenfield.vn', N'Admin', 1),
('nguyenvanan', @mk, N'Nguyễn Văn An',     '0905678123', 'an.nguyen@gmail.com', N'KhachHang', 1),
('lehoangphuc', @mk, N'Lê Hoàng Phúc',     '0903222111', 'phuc.le@gmail.com',   N'KhachHang', 1),
('phamquocbao', @mk, N'Phạm Quốc Bảo',     '0918456789', 'bao.pham@gmail.com',  N'KhachHang', 1),
('vothanhtam',  @mk, N'Võ Thanh Tâm',      '0939777888', 'tam.vo@gmail.com',    N'KhachHang', 1),
('nguyenthilan',@mk, N'Nguyễn Thị Lan',    '0912888456', 'lan.nguyen@gmail.com',N'KhachHang', 1),
('nguyenhuunghia',@mk,N'Nguyễn Hữu Nghĩa', '0938555010', 'nghia.nguyen@gmail.com',N'KhachHang', 1),
('tranvanb',    @mk, N'Trần Văn Bình',     '0987000111', 'binh.tran@gmail.com', N'KhachHang', 0);

INSERT INTO LoaiSan (TenLoai, SoNguoi, MoTa) VALUES
(N'Sân 5 người', 5, N'Kích thước khoảng 20 x 40 m'),
(N'Sân 7 người', 7, N'Kích thước khoảng 30 x 50 m');

INSERT INTO San (TenSan, MaLoai, MoTa, HinhAnh, TrangThai) VALUES
(N'Sân A1', 1, N'Cỏ nhân tạo thế hệ mới, đèn LED 8 trụ, phòng thay đồ', 'san-a1.jpg', N'Hoạt động'),
(N'Sân A2', 1, N'Gần bãi giữ xe, có mái che khán đài', 'san-a2.jpg', N'Hoạt động'),
(N'Sân A3', 1, N'Cỏ mới thay 2026, phòng thay đồ', 'san-a3.jpg', N'Hoạt động'),
(N'Sân B1', 2, N'Sân rộng 25 x 45 m, đèn LED', 'san-b1.jpg', N'Hoạt động'),
(N'Sân B2', 2, N'Có khu vực nghỉ, nước uống', 'san-b2.jpg', N'Hoạt động'),
(N'Sân C1', 2, N'Có mái che toàn bộ, đá mưa được', 'san-c1.jpg', N'Hoạt động');

INSERT INTO KhungGio (GioBatDau, GioKetThuc) VALUES
('06:00','07:30'), ('07:30','09:00'), ('09:00','10:30'), ('14:00','15:30'), ('15:30','17:00'),
('17:00','18:30'), ('18:30','20:00'), ('20:00','21:30'), ('21:30','23:00');

-- Bảng giá: 2 loại sân x 9 khung giờ x 2 loại ngày = 36 mức giá
INSERT INTO BangGia (MaLoai, MaKhungGio, LoaiNgay, DonGia) VALUES
(1,1,N'Ngày thường',180000),(1,2,N'Ngày thường',180000),(1,3,N'Ngày thường',180000),
(1,4,N'Ngày thường',200000),(1,5,N'Ngày thường',220000),(1,6,N'Ngày thường',250000),
(1,7,N'Ngày thường',250000),(1,8,N'Ngày thường',250000),(1,9,N'Ngày thường',200000),
(1,1,N'Cuối tuần',200000),(1,2,N'Cuối tuần',200000),(1,3,N'Cuối tuần',200000),
(1,4,N'Cuối tuần',220000),(1,5,N'Cuối tuần',250000),(1,6,N'Cuối tuần',300000),
(1,7,N'Cuối tuần',300000),(1,8,N'Cuối tuần',300000),(1,9,N'Cuối tuần',250000),
(2,1,N'Ngày thường',300000),(2,2,N'Ngày thường',300000),(2,3,N'Ngày thường',300000),
(2,4,N'Ngày thường',320000),(2,5,N'Ngày thường',350000),(2,6,N'Ngày thường',400000),
(2,7,N'Ngày thường',400000),(2,8,N'Ngày thường',400000),(2,9,N'Ngày thường',350000),
(2,1,N'Cuối tuần',350000),(2,2,N'Cuối tuần',350000),(2,3,N'Cuối tuần',350000),
(2,4,N'Cuối tuần',380000),(2,5,N'Cuối tuần',400000),(2,6,N'Cuối tuần',450000),
(2,7,N'Cuối tuần',450000),(2,8,N'Cuối tuần',450000),(2,9,N'Cuối tuần',400000);
GO

-- Đơn đã hoàn thành từ 01/06/2026 đến 30/11/2026 (2 trận mỗi ngày) để có số liệu thống kê
SET DATEFIRST 1;
DECLARE @d DATE = '2026-06-01', @i INT = 0, @k INT, @san INT, @kg INT, @nd INT,
        @ln NVARCHAR(20), @gia DECIMAL(12,0);
WHILE @d <= '2026-11-30'
BEGIN
    SET @k = 1;
    WHILE @k <= 2
    BEGIN
        SET @san = ((@i * 2 + @k) % 6) + 1;          -- 2 trận/ngày luôn ở 2 sân khác nhau
        SET @kg  = ((@i + @k * 4) % 9) + 1;
        SET @nd  = ((@i + @k) % 6) + 2;              -- khách hàng có MaND từ 2 đến 7
        SET @ln  = CASE WHEN DATEPART(WEEKDAY, @d) >= 6 THEN N'Cuối tuần' ELSE N'Ngày thường' END;
        SELECT @gia = bg.DonGia FROM BangGia bg JOIN San s ON s.MaLoai = bg.MaLoai
        WHERE s.MaSan = @san AND bg.MaKhungGio = @kg AND bg.LoaiNgay = @ln;
        INSERT INTO DatSan (MaND, MaSan, MaKhungGio, NgayDa, TongTien, TrangThai, NgayDat)
        VALUES (@nd, @san, @kg, @d, @gia, N'Hoàn thành', DATEADD(DAY, -2, CAST(@d AS DATETIME)));
        INSERT INTO ThanhToan (MaDatSan, SoTien, PhuongThuc, NgayThanhToan)
        VALUES (SCOPE_IDENTITY(), @gia, CASE WHEN @i % 3 = 0 THEN N'Chuyển khoản' ELSE N'Tiền mặt' END, CAST(@d AS DATETIME));
        SET @k += 1;
    END
    SET @d = DATEADD(DAY, 1, @d);
    SET @i += 1;
END
GO

-- Một vài đơn đã hủy và đơn sắp tới (tháng 12/2026) để demo duyệt / hủy đơn
INSERT INTO DatSan (MaND, MaSan, MaKhungGio, NgayDa, TongTien, TrangThai, GhiChu) VALUES
(2, 3, 5, '2026-10-28', 220000, N'Đã hủy',       NULL),
(6, 3, 3, '2026-10-30', 180000, N'Đã hủy',       NULL),
(2, 1, 1, '2026-12-20', 200000, N'Chờ xác nhận', N'Đội FC Sinh viên CNTT'),
(6, 5, 7, '2026-12-16', 400000, N'Chờ xác nhận', NULL),
(3, 4, 6, '2026-12-19', 450000, N'Đã xác nhận',  NULL),
(4, 1, 7, '2026-12-18', 250000, N'Đã xác nhận',  NULL),
(5, 6, 8, '2026-12-21', 450000, N'Chờ xác nhận', NULL);
GO

/* ============================ 4. KIỂM TRA ============================= */
SELECT N'Số người dùng' AS ThongTin, COUNT(*) AS SoLuong FROM NguoiDung
UNION ALL SELECT N'Số sân', COUNT(*) FROM San
UNION ALL SELECT N'Số khung giờ', COUNT(*) FROM KhungGio
UNION ALL SELECT N'Số mức giá', COUNT(*) FROM BangGia
UNION ALL SELECT N'Số đơn đặt sân', COUNT(*) FROM DatSan;
GO
