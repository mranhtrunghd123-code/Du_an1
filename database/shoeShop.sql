/* ============================================================================
   HỆ THỐNG QUẢN LÝ CỬA HÀNG GIÀY THỂ THAO - SHOE SHOP (RUNMAX)
   Hệ quản trị CSDL: Microsoft SQL Server
   Database Name   : shoeShop
   Số lượng bảng   : 20 bảng (Khớp 100% với 20 Entity trong HibernateUtil - hbm2ddl.auto=validate)
   ============================================================================ */

USE master;
GO

-- Tạo database mới nếu chưa tồn tại
IF DB_ID(N'shoeShop') IS NULL
BEGIN
    CREATE DATABASE shoeShop;
END
GO

USE shoeShop;
GO

/* ============================================================================
   PHẦN 1: XÓA CÁC BẢNG CŨ (NẾU CHẠY LẠI SCRIPT TỪ ĐẦU)
   Thứ tự xóa ngược theo ràng buộc khóa ngoại (FK)
   ============================================================================ */
IF OBJECT_ID(N'dbo.LICH_SU_KHO', N'U') IS NOT NULL DROP TABLE dbo.LICH_SU_KHO;
IF OBJECT_ID(N'dbo.LICH_SU_HOA_DON', N'U') IS NOT NULL DROP TABLE dbo.LICH_SU_HOA_DON;
IF OBJECT_ID(N'dbo.THANH_TOAN', N'U') IS NOT NULL DROP TABLE dbo.THANH_TOAN;
IF OBJECT_ID(N'dbo.HOA_DON_CHI_TIET', N'U') IS NOT NULL DROP TABLE dbo.HOA_DON_CHI_TIET;
IF OBJECT_ID(N'dbo.HOA_DON', N'U') IS NOT NULL DROP TABLE dbo.HOA_DON;
IF OBJECT_ID(N'dbo.PHUONG_THUC_THANH_TOAN', N'U') IS NOT NULL DROP TABLE dbo.PHUONG_THUC_THANH_TOAN;
IF OBJECT_ID(N'dbo.PHIEU_GIAM_GIA', N'U') IS NOT NULL DROP TABLE dbo.PHIEU_GIAM_GIA;
IF OBJECT_ID(N'dbo.SAN_PHAM_CHI_TIET', N'U') IS NOT NULL DROP TABLE dbo.SAN_PHAM_CHI_TIET;
IF OBJECT_ID(N'dbo.SAN_PHAM', N'U') IS NOT NULL DROP TABLE dbo.SAN_PHAM;
IF OBJECT_ID(N'dbo.DE_GIAY', N'U') IS NOT NULL DROP TABLE dbo.DE_GIAY;
IF OBJECT_ID(N'dbo.KICH_CO', N'U') IS NOT NULL DROP TABLE dbo.KICH_CO;
IF OBJECT_ID(N'dbo.MAU_SAC', N'U') IS NOT NULL DROP TABLE dbo.MAU_SAC;
IF OBJECT_ID(N'dbo.MUC_DICH_SU_DUNG', N'U') IS NOT NULL DROP TABLE dbo.MUC_DICH_SU_DUNG;
IF OBJECT_ID(N'dbo.CHAT_LIEU', N'U') IS NOT NULL DROP TABLE dbo.CHAT_LIEU;
IF OBJECT_ID(N'dbo.THUONG_HIEU', N'U') IS NOT NULL DROP TABLE dbo.THUONG_HIEU;
IF OBJECT_ID(N'dbo.DIA_CHI_KHACH_HANG', N'U') IS NOT NULL DROP TABLE dbo.DIA_CHI_KHACH_HANG;
IF OBJECT_ID(N'dbo.KHACH_HANG', N'U') IS NOT NULL DROP TABLE dbo.KHACH_HANG;
IF OBJECT_ID(N'dbo.NHAN_VIEN', N'U') IS NOT NULL DROP TABLE dbo.NHAN_VIEN;
IF OBJECT_ID(N'dbo.TAI_KHOAN', N'U') IS NOT NULL DROP TABLE dbo.TAI_KHOAN;
IF OBJECT_ID(N'dbo.VAI_TRO', N'U') IS NOT NULL DROP TABLE dbo.VAI_TRO;
GO

/* ============================================================================
   PHẦN 2: TẠO CẤU TRÚC 20 BẢNG & RÀNG BUỘC (PK, FK, UNIQUE, DEFAULT)
   ============================================================================ */

-- 1. VAI_TRO (Role)
CREATE TABLE dbo.VAI_TRO (
    VaiTroID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaVaiTro   VARCHAR(20)       NOT NULL UNIQUE,
    TenVaiTro  NVARCHAR(50)      NOT NULL,
    MoTa       NVARCHAR(255)     NULL
);
GO

-- 2. TAI_KHOAN (Account)
CREATE TABLE dbo.TAI_KHOAN (
    TaiKhoanID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    VaiTroID     INT               NOT NULL,
    TenDangNhap  VARCHAR(50)       NOT NULL UNIQUE,
    MatKhau      VARCHAR(255)      NOT NULL,
    Email        VARCHAR(100)      NULL,
    TrangThai    BIT               NULL DEFAULT (1),
    CONSTRAINT FK_TAI_KHOAN_VAI_TRO FOREIGN KEY (VaiTroID) REFERENCES dbo.VAI_TRO(VaiTroID)
);
GO

-- 3. NHAN_VIEN (Employee)
CREATE TABLE dbo.NHAN_VIEN (
    NhanVienID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TaiKhoanID   INT               NOT NULL UNIQUE,
    MaNhanVien   VARCHAR(20)       NOT NULL UNIQUE,
    HoTen        NVARCHAR(100)     NOT NULL,
    GioiTinh     NVARCHAR(10)      NULL,
    NgaySinh     DATE              NULL,
    SoDienThoai  VARCHAR(15)       NULL,
    DiaChi       NVARCHAR(255)     NULL,
    TrangThai    BIT               NULL DEFAULT (1),
    CONSTRAINT FK_NHAN_VIEN_TAI_KHOAN FOREIGN KEY (TaiKhoanID) REFERENCES dbo.TAI_KHOAN(TaiKhoanID)
);
GO

-- 4. KHACH_HANG (Customer)
CREATE TABLE dbo.KHACH_HANG (
    KhachHangID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaKhachHang  VARCHAR(20)       NOT NULL UNIQUE,
    HoTen        NVARCHAR(100)     NOT NULL,
    SoDienThoai  VARCHAR(15)       NULL,
    Email        VARCHAR(100)      NULL,
    NgayTao      DATETIME          NULL DEFAULT (GETDATE()),
    TrangThai    BIT               NULL DEFAULT (1)
);
GO

-- 5. DIA_CHI_KHACH_HANG (CustomerAddress)
CREATE TABLE dbo.DIA_CHI_KHACH_HANG (
    DiaChiID       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    KhachHangID    INT               NOT NULL,
    DiaChiChiTiet  NVARCHAR(255)     NOT NULL,
    PhuongXa       NVARCHAR(100)     NULL,
    TinhThanhPho   NVARCHAR(100)     NULL,
    MacDinh        BIT               NULL DEFAULT (0),
    CONSTRAINT FK_DIA_CHI_KHACH_HANG FOREIGN KEY (KhachHangID) REFERENCES dbo.KHACH_HANG(KhachHangID)
);
GO

-- 6. THUONG_HIEU (Brand)
CREATE TABLE dbo.THUONG_HIEU (
    ThuongHieuID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaThuongHieu   VARCHAR(20)       NOT NULL UNIQUE,
    TenThuongHieu  NVARCHAR(100)     NOT NULL,
    TrangThai      BIT               NULL DEFAULT (1)
);
GO

-- 7. CHAT_LIEU (Material)
CREATE TABLE dbo.CHAT_LIEU (
    ChatLieuID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaChatLieu   VARCHAR(20)       NOT NULL UNIQUE,
    TenChatLieu  NVARCHAR(100)     NOT NULL,
    TrangThai    BIT               NULL DEFAULT (1)
);
GO

-- 8. MUC_DICH_SU_DUNG (UsagePurpose)
CREATE TABLE dbo.MUC_DICH_SU_DUNG (
    MucDichID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaMucDich   VARCHAR(20)       NOT NULL UNIQUE,
    TenMucDich  NVARCHAR(100)     NOT NULL,
    TrangThai   BIT               NULL DEFAULT (1)
);
GO

-- 9. MAU_SAC (Color)
CREATE TABLE dbo.MAU_SAC (
    MauSacID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaMau      VARCHAR(20)       NOT NULL UNIQUE,
    TenMau     NVARCHAR(50)      NOT NULL,
    TrangThai  BIT               NULL DEFAULT (1)
);
GO

-- 10. KICH_CO (Size)
CREATE TABLE dbo.KICH_CO (
    KichCoID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaKichCo   VARCHAR(20)       NOT NULL UNIQUE,
    TenKichCo  NVARCHAR(20)      NOT NULL,
    TrangThai  BIT               NULL DEFAULT (1)
);
GO

-- 11. DE_GIAY (Sole)
CREATE TABLE dbo.DE_GIAY (
    DeGiayID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaDeGiay   VARCHAR(20)       NOT NULL UNIQUE,
    TenDeGiay  NVARCHAR(100)     NOT NULL,
    TrangThai  BIT               NULL DEFAULT (1)
);
GO

-- 12. SAN_PHAM (Product)
CREATE TABLE dbo.SAN_PHAM (
    SanPhamID     INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ThuongHieuID  INT               NOT NULL,
    ChatLieuID    INT               NOT NULL,
    MucDichID     INT               NOT NULL,
    MaSP          VARCHAR(20)       NOT NULL UNIQUE,
    TenSP         NVARCHAR(150)     NOT NULL,
    MoTa          NVARCHAR(500)     NULL,
    HinhAnh       VARCHAR(255)      NULL,
    TrangThai     BIT               NULL DEFAULT (1),
    CONSTRAINT FK_SAN_PHAM_THUONG_HIEU FOREIGN KEY (ThuongHieuID) REFERENCES dbo.THUONG_HIEU(ThuongHieuID),
    CONSTRAINT FK_SAN_PHAM_CHAT_LIEU   FOREIGN KEY (ChatLieuID)   REFERENCES dbo.CHAT_LIEU(ChatLieuID),
    CONSTRAINT FK_SAN_PHAM_MUC_DICH    FOREIGN KEY (MucDichID)    REFERENCES dbo.MUC_DICH_SU_DUNG(MucDichID)
);
GO

-- 13. SAN_PHAM_CHI_TIET (ProductDetail - Biến thể sản phẩm)
CREATE TABLE dbo.SAN_PHAM_CHI_TIET (
    SPCTID      INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    SanPhamID   INT               NOT NULL,
    MauSacID    INT               NOT NULL,
    KichCoID    INT               NOT NULL,
    DeGiayID    INT               NOT NULL,
    GiaNhap     DECIMAL(18, 2)    NOT NULL,
    GiaBan      DECIMAL(18, 2)    NOT NULL,
    SoLuongTon  INT               NULL DEFAULT (0),
    HinhAnh     VARCHAR(255)      NULL,
    TrangThai   BIT               NULL DEFAULT (1),
    CONSTRAINT UQ_SAN_PHAM_CHI_TIET UNIQUE (SanPhamID, MauSacID, KichCoID, DeGiayID),
    CONSTRAINT FK_SPCT_SAN_PHAM FOREIGN KEY (SanPhamID) REFERENCES dbo.SAN_PHAM(SanPhamID),
    CONSTRAINT FK_SPCT_MAU_SAC  FOREIGN KEY (MauSacID)  REFERENCES dbo.MAU_SAC(MauSacID),
    CONSTRAINT FK_SPCT_KICH_CO  FOREIGN KEY (KichCoID)  REFERENCES dbo.KICH_CO(KichCoID),
    CONSTRAINT FK_SPCT_DE_GIAY  FOREIGN KEY (DeGiayID)  REFERENCES dbo.DE_GIAY(DeGiayID)
);
GO

-- 14. PHIEU_GIAM_GIA (DiscountVoucher)
CREATE TABLE dbo.PHIEU_GIAM_GIA (
    PhieuGiamGiaID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaPhieu         VARCHAR(20)       NOT NULL UNIQUE,
    TenPhieu        NVARCHAR(100)     NOT NULL,
    LoaiGiam        VARCHAR(20)       NOT NULL, -- PERCENT / PHAN_TRAM / TIEN_MAT
    GiaTriGiam      DECIMAL(18, 2)    NOT NULL,
    GiamToiDa       DECIMAL(18, 2)    NULL,
    DonToiThieu     DECIMAL(18, 2)    NULL DEFAULT (0),
    SoLuong         INT               NOT NULL,
    NgayBatDau      DATETIME          NOT NULL,
    NgayKetThuc     DATETIME          NOT NULL,
    TrangThai       BIT               NULL DEFAULT (1)
);
GO

-- 15. PHUONG_THUC_THANH_TOAN (PaymentMethod)
CREATE TABLE dbo.PHUONG_THUC_THANH_TOAN (
    PhuongThucID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaPhuongThuc   VARCHAR(20)       NOT NULL UNIQUE,
    TenPhuongThuc  NVARCHAR(100)     NOT NULL,
    TrangThai      BIT               NULL DEFAULT (1)
);
GO

-- 16. HOA_DON (Invoice)
CREATE TABLE dbo.HOA_DON (
    HoaDonID        INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    KhachHangID     INT               NULL,
    NhanVienID      INT               NOT NULL,
    PhieuGiamGiaID  INT               NULL,
    MaHoaDon        VARCHAR(20)       NOT NULL UNIQUE,
    TienHang        DECIMAL(18, 2)    NOT NULL,
    TienGiam        DECIMAL(18, 2)    NULL DEFAULT (0),
    TongTien        DECIMAL(18, 2)    NOT NULL,
    NgayTao         DATETIME          NULL DEFAULT (GETDATE()),
    TrangThai       NVARCHAR(30)      NULL DEFAULT (N'Chờ thanh toán'),
    GhiChu          NVARCHAR(255)     NULL,
    CONSTRAINT FK_HOA_DON_KHACH_HANG     FOREIGN KEY (KhachHangID)    REFERENCES dbo.KHACH_HANG(KhachHangID),
    CONSTRAINT FK_HOA_DON_NHAN_VIEN      FOREIGN KEY (NhanVienID)     REFERENCES dbo.NHAN_VIEN(NhanVienID),
    CONSTRAINT FK_HOA_DON_PHIEU_GIAM_GIA FOREIGN KEY (PhieuGiamGiaID) REFERENCES dbo.PHIEU_GIAM_GIA(PhieuGiamGiaID)
);
GO

-- 17. HOA_DON_CHI_TIET (InvoiceDetail)
CREATE TABLE dbo.HOA_DON_CHI_TIET (
    HoaDonChiTietID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    HoaDonID         INT               NOT NULL,
    SPCTID           INT               NOT NULL,
    SoLuong          INT               NOT NULL,
    DonGia           DECIMAL(18, 2)    NOT NULL,
    ThanhTien        DECIMAL(18, 2)    NOT NULL,
    CONSTRAINT FK_HDCT_HOA_DON FOREIGN KEY (HoaDonID) REFERENCES dbo.HOA_DON(HoaDonID),
    CONSTRAINT FK_HDCT_SPCT    FOREIGN KEY (SPCTID)   REFERENCES dbo.SAN_PHAM_CHI_TIET(SPCTID)
);
GO

-- 18. THANH_TOAN (Payment - Hỗ trợ Tiền mặt, Quét QR VietQR, Thanh toán kết hợp)
CREATE TABLE dbo.THANH_TOAN (
    ThanhToanID       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    HoaDonID          INT               NOT NULL,
    PhuongThucID      INT               NOT NULL,
    SoTien            DECIMAL(18, 2)    NOT NULL,
    MaGiaoDich        VARCHAR(100)      NULL,
    NgayThanhToan     DATETIME          NULL DEFAULT (GETDATE()),
    TrangThai         NVARCHAR(30)      NULL,
    TienKhachDua      DECIMAL(18, 2)    NULL,
    TienThua          DECIMAL(18, 2)    NULL,
    GhiChu            NVARCHAR(255)     NULL,
    NhanVienThucHien  NVARCHAR(100)     NULL,
    CONSTRAINT FK_THANH_TOAN_HOA_DON      FOREIGN KEY (HoaDonID)     REFERENCES dbo.HOA_DON(HoaDonID),
    CONSTRAINT FK_THANH_TOAN_PHUONG_THUC  FOREIGN KEY (PhuongThucID) REFERENCES dbo.PHUONG_THUC_THANH_TOAN(PhuongThucID)
);
GO

-- 19. LICH_SU_HOA_DON (InvoiceHistory)
CREATE TABLE dbo.LICH_SU_HOA_DON (
    LichSuHoaDonID  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    HoaDonID        INT               NOT NULL,
    NguoiThaoTac    NVARCHAR(100)     NOT NULL,
    HanhDong        NVARCHAR(255)     NOT NULL,
    ThoiGian        DATETIME          NULL DEFAULT (GETDATE()),
    CONSTRAINT FK_LICH_SU_HOA_DON FOREIGN KEY (HoaDonID) REFERENCES dbo.HOA_DON(HoaDonID)
);
GO

-- 20. LICH_SU_KHO (InventoryHistory)
CREATE TABLE dbo.LICH_SU_KHO (
    LichSuKhoID   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    SPCTID        INT               NOT NULL,
    LoaiGiaoDich  NVARCHAR(30)      NOT NULL,
    SoLuong       INT               NOT NULL,
    TonTruoc      INT               NOT NULL,
    TonSau        INT               NOT NULL,
    NgayTao       DATETIME          NULL DEFAULT (GETDATE()),
    GhiChu        NVARCHAR(255)     NULL,
    CONSTRAINT FK_LICH_SU_KHO_SPCT FOREIGN KEY (SPCTID) REFERENCES dbo.SAN_PHAM_CHI_TIET(SPCTID)
);
GO

/* ============================================================================
   PHẦN 3: DỮ LIỆU KHỞI TẠO & DỮ LIỆU MẪU CHUẨN CHO HỆ THỐNG
   ============================================================================ */

-- 1. Vai trò (Mã vai trò QL và NV được dùng trực tiếp trong Auth/Filter/Sidebar)
INSERT INTO dbo.VAI_TRO (MaVaiTro, TenVaiTro, MoTa) VALUES
('QL', N'Quản lý',   N'Quản lý toàn bộ hệ thống'),
('NV', N'Nhân viên', N'Nhân viên bán hàng tại quầy');
GO

-- 2. Tài khoản đăng nhập
--    Quản lý  : admin@gmail.com / 123456
--    Nhân viên: nv01@gmail.com  / 123456
INSERT INTO dbo.TAI_KHOAN (VaiTroID, TenDangNhap, MatKhau, Email, TrangThai) VALUES
(1, 'admin',      '123456', 'admin@gmail.com', 1),
(2, 'nhanvien01', '$2a$12$qajwGThz2RlPSxjeYAePM.kxwL5yAKBLYQkbPMpxh571hZLMzZyEa', 'nv01@gmail.com', 1);
GO

-- 3. Nhân viên
INSERT INTO dbo.NHAN_VIEN (TaiKhoanID, MaNhanVien, HoTen, GioiTinh, NgaySinh, SoDienThoai, DiaChi, TrangThai) VALUES
(1, 'NV001', N'Nguyễn Văn An', N'Nam', '2000-01-01', '0901234567', N'Hà Nội',    1),
(2, 'NV002', N'Trần Thị Bình', N'Nữ',  '2002-05-10', '0907654321', N'Hải Dương', 1);
GO

-- 4. Khách hàng
INSERT INTO dbo.KHACH_HANG (MaKhachHang, HoTen, SoDienThoai, Email, NgayTao, TrangThai) VALUES
('KH001', N'Nguyễn Văn An',  '0901111111', 'an@gmail.com',            GETDATE(), 1),
('KH002', N'Trần Thị Bình',  '0902222222', 'binh@gmail.com',          GETDATE(), 1),
('KH003', N'Lê Văn Cường',   '0903333333', 'cuong@gmail.com',         GETDATE(), 1),
('KH004', N'Phan Ngọc Trung','0904444444', 'mranhtrunghd123@gmail.com', GETDATE(), 1);
GO

-- 5. Địa chỉ khách hàng
INSERT INTO dbo.DIA_CHI_KHACH_HANG (KhachHangID, DiaChiChiTiet, PhuongXa, TinhThanhPho, MacDinh) VALUES
(1, N'Số 10 đường Nguyễn Trãi', N'Thanh Xuân', N'Hà Nội',    1),
(1, N'Số 20 đường Lê Lợi',      N'Ngô Quyền',  N'Hải Phòng', 0),
(2, N'Số 15 đường Trần Phú',    N'Trần Phú',   N'Hải Dương', 1),
(3, N'Số 30 đường Cầu Giấy',    N'Dịch Vọng',  N'Hà Nội',    1);
GO

-- 6. Thuộc tính sản phẩm
INSERT INTO dbo.THUONG_HIEU (MaThuongHieu, TenThuongHieu, TrangThai) VALUES
('TH01', N'Nike',   1),
('TH02', N'Adidas', 1),
('TH03', N'Puma',   1);
GO

INSERT INTO dbo.CHAT_LIEU (MaChatLieu, TenChatLieu, TrangThai) VALUES
('CL01', N'Vải lưới',    1),
('CL02', N'Da tổng hợp', 1),
('CL03', N'Cao su',      1);
GO

INSERT INTO dbo.MUC_DICH_SU_DUNG (MaMucDich, TenMucDich, TrangThai) VALUES
('MD01', N'Chạy bộ',    1),
('MD02', N'Đi bộ',      1),
('MD03', N'Tập gym',    1),
('MD04', N'Thời trang', 1);
GO

INSERT INTO dbo.MAU_SAC (MaMau, TenMau, TrangThai) VALUES
('MS01', N'Đen',   1),
('MS02', N'Trắng', 1),
('MS03', N'Xanh',  1);
GO

INSERT INTO dbo.KICH_CO (MaKichCo, TenKichCo, TrangThai) VALUES
('KC38', N'38', 1),
('KC39', N'39', 1),
('KC40', N'40', 1),
('KC41', N'41', 1);
GO

INSERT INTO dbo.DE_GIAY (MaDeGiay, TenDeGiay, TrangThai) VALUES
('DG01', N'Đế cao su', 1),
('DG02', N'Đế EVA',    1);
GO

-- 7. Sản phẩm
INSERT INTO dbo.SAN_PHAM (ThuongHieuID, ChatLieuID, MucDichID, MaSP, TenSP, MoTa, TrangThai) VALUES
(1, 1, 1, 'SP001', N'Nike Air Zoom',     N'Giày chạy bộ nhẹ và êm',    1),
(2, 1, 1, 'SP002', N'Adidas Ultraboost', N'Giày chạy bộ đệm êm',       1),
(3, 2, 4, 'SP003', N'Puma Runner',       N'Giày thể thao thời trang',  1);
GO

-- 8. Biến thể sản phẩm (SAN_PHAM_CHI_TIET)
INSERT INTO dbo.SAN_PHAM_CHI_TIET (SanPhamID, MauSacID, KichCoID, DeGiayID, GiaNhap, GiaBan, SoLuongTon, TrangThai) VALUES
(1, 1, 3, 1, 1200000.00, 1890000.00, 15, 1), -- Nike Air Zoom | Đen - Sz 40 - Đế cao su
(1, 2, 4, 1, 1200000.00, 1890000.00, 13, 1), -- Nike Air Zoom | Trắng - Sz 41 - Đế cao su
(2, 1, 3, 2, 1800000.00, 2390000.00, 25, 1), -- Adidas Ultraboost | Đen - Sz 40 - Đế EVA
(3, 3, 2, 1,  800000.00, 1190000.00, 12, 1), -- Puma Runner | Xanh - Sz 39 - Đế cao su
(3, 1, 1, 2,  750000.00, 1090000.00, 10, 1), -- Puma Runner | Đen - Sz 38 - Đế EVA
(2, 2, 4, 2, 1800000.00, 2390000.00,  0, 1); -- Adidas Ultraboost | Trắng - Sz 41 (Tồn 0 - test cảnh báo hết hàng)
GO

-- 9. Phương thức thanh toán (Mã PT01, PT02, QR, CARD được ánh xạ trực tiếp trong POS)
INSERT INTO dbo.PHUONG_THUC_THANH_TOAN (MaPhuongThuc, TenPhuongThuc, TrangThai) VALUES
('PT01', N'Tiền mặt',             1),
('PT02', N'Chuyển khoản',         1),
('QR',   N'Quét mã QR (VietQR)',  1),
('CARD', N'Thẻ ngân hàng - POS',  1);
GO

-- 10. Phiếu giảm giá (Voucher)
INSERT INTO dbo.PHIEU_GIAM_GIA (MaPhieu, TenPhieu, LoaiGiam, GiaTriGiam, GiamToiDa, DonToiThieu, SoLuong, NgayBatDau, NgayKetThuc, TrangThai) VALUES
('PGG01',         N'Giảm 10%',                                          'PHAN_TRAM', 10.00,     200000.00, 500000.00,  100, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 1),
('PGG02',         N'Giảm 50.000 đồng',                                  'TIEN_MAT',  50000.00,   50000.00, 300000.00,   50, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 1),
('BLACKFRIDAY20', N'Siêu Sale Black Friday - Giảm 20% Toàn Bộ Sản Phẩm','PERCENT',   20.00,     NULL,      0.00,      9999, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 1),
('CLEARANCE35',   N'Xả Kho Cuối Mùa - Giảm 35% Đón Mẫu Mới',            'PERCENT',   35.00,     500000.00, 0.00,      5000, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 1);
GO

-- 11. Hóa đơn mẫu (Để màn hình Thống kê & Quản lý hóa đơn có sẵn dữ liệu kiểm thử)
INSERT INTO dbo.HOA_DON (KhachHangID, NhanVienID, PhieuGiamGiaID, MaHoaDon, TienHang, TienGiam, TongTien, NgayTao, TrangThai, GhiChu) VALUES
(1, 1, 2,    'HD00001', 1890000.00,  50000.00, 1840000.00, GETDATE(), N'Đã thanh toán', N'Thanh toán tiền mặt tại quầy'),
(4, 1, 4,    'HD00002', 3580000.00, 500000.00, 3080000.00, GETDATE(), N'Đã thanh toán', N'Thanh toán kết hợp Tiền mặt + VietQR');
GO

-- 12. Chi tiết hóa đơn mẫu
INSERT INTO dbo.HOA_DON_CHI_TIET (HoaDonID, SPCTID, SoLuong, DonGia, ThanhTien) VALUES
(1, 1, 1, 1890000.00, 1890000.00),
(2, 3, 1, 2390000.00, 2390000.00),
(2, 4, 1, 1190000.00, 1190000.00);
GO

-- 13. Thanh toán mẫu (Đơn 1: Tiền mặt; Đơn 2: Kết hợp Tiền mặt + QR)
INSERT INTO dbo.THANH_TOAN (HoaDonID, PhuongThucID, SoTien, MaGiaoDich, NgayThanhToan, TrangThai, TienKhachDua, TienThua, GhiChu, NhanVienThucHien) VALUES
(1, 1, 1840000.00, NULL,        GETDATE(), N'Thành công', 2000000.00, 160000.00, N'Tiền mặt tại quầy',                          N'Nguyễn Văn An'),
(2, 1, 1540000.00, NULL,        GETDATE(), N'Thành công', 1540000.00,      0.00, N'Thanh toán kết hợp: Tiền mặt',               N'Nguyễn Văn An'),
(2, 3, 1540000.00, 'FTHD00002', GETDATE(), N'Thành công', 1540000.00,      0.00, N'CK VietQR [Vietcombank - Phan Ngọc Trung]',  N'Nguyễn Văn An');
GO

-- 14. Lịch sử hóa đơn mẫu
INSERT INTO dbo.LICH_SU_HOA_DON (HoaDonID, NguoiThaoTac, HanhDong, ThoiGian) VALUES
(1, N'Nguyễn Văn An', N'Tạo hóa đơn và thanh toán tiền mặt thành công', GETDATE()),
(2, N'Nguyễn Văn An', N'Tạo hóa đơn và thanh toán kết hợp thành công',  GETDATE());
GO

-- 15. Lịch sử kho mẫu
INSERT INTO dbo.LICH_SU_KHO (SPCTID, LoaiGiaoDich, SoLuong, TonTruoc, TonSau, NgayTao, GhiChu) VALUES
(1, N'XUAT_BAN', 1, 16, 15, GETDATE(), N'Xuất bán theo hóa đơn HD00001'),
(3, N'XUAT_BAN', 1, 26, 25, GETDATE(), N'Xuất bán theo hóa đơn HD00002'),
(4, N'XUAT_BAN', 1, 13, 12, GETDATE(), N'Xuất bán theo hóa đơn HD00002');
GO
