-- =============================================
-- HỆ THỐNG QUẢN LÝ BÁN HÀNG (BẢN TỐI ƯU & LOGIC)
-- Cơ sở dữ liệu SQL Server
-- Project: QuanLyQuanCafe
-- =============================================

CREATE DATABASE QuanLyQuanCafe;
GO

USE QuanLyQuanCafe;
GO

-- Xóa bảng cũ nếu tồn tại (theo thứ tự ngược lại của khóa ngoại)
IF OBJECT_ID('ChiTietPhieuNhap', 'U') IS NOT NULL DROP TABLE ChiTietPhieuNhap;
IF OBJECT_ID('PhieuNhap', 'U') IS NOT NULL DROP TABLE PhieuNhap;
IF OBJECT_ID('ChiTietHoaDon', 'U') IS NOT NULL DROP TABLE ChiTietHoaDon;
IF OBJECT_ID('CongThuc', 'U') IS NOT NULL DROP TABLE CongThuc;
IF OBJECT_ID('HoaDon', 'U') IS NOT NULL DROP TABLE HoaDon;
IF OBJECT_ID('LichLam', 'U') IS NOT NULL DROP TABLE LichLam;
IF OBJECT_ID('SanPham', 'U') IS NOT NULL DROP TABLE SanPham;
IF OBJECT_ID('LoaiSanPham', 'U') IS NOT NULL DROP TABLE LoaiSanPham;
IF OBJECT_ID('HangHoa', 'U') IS NOT NULL DROP TABLE HangHoa;
IF OBJECT_ID('NhaCungCap', 'U') IS NOT NULL DROP TABLE NhaCungCap;
IF OBJECT_ID('NhanVien', 'U') IS NOT NULL DROP TABLE NhanVien;
GO

-- 1. BẢNG NHÂN VIÊN
CREATE TABLE NhanVien (
    MaNV            NVARCHAR(10)    NOT NULL,
    HoTenNV         NVARCHAR(100)   NOT NULL,
    GioiTinh        NVARCHAR(5)     NULL,
    NgaySinh        DATE            NULL,
    SDT             NVARCHAR(15)    NULL,
    ChucVu          NVARCHAR(50)    NULL,
    MatKhau         NVARCHAR(50)    NOT NULL DEFAULT N'123',
    TrangThai       NVARCHAR(20)    DEFAULT N'Đang làm',
    CONSTRAINT PK_NhanVien PRIMARY KEY (MaNV)
);
GO

-- 2. BẢNG NHÀ CUNG CẤP
CREATE TABLE NhaCungCap (
    MaNCC           NVARCHAR(10)    NOT NULL,
    TenNCC          NVARCHAR(150)   NOT NULL,
    SDT             NVARCHAR(15)    NULL,
    DiaChi          NVARCHAR(200)   NULL,
    Email           NVARCHAR(100)   NULL,
    CONSTRAINT PK_NhaCungCap PRIMARY KEY (MaNCC)
);
GO

-- 3. BẢNG HÀNG HÓA (NGUYÊN LIỆU) - Dùng FLOAT cho số lượng để chính xác hơn (kg, lít)
CREATE TABLE HangHoa (
    MaHH            NVARCHAR(10)    NOT NULL,
    TenHH           NVARCHAR(150)   NOT NULL,
    DonViTinh       NVARCHAR(20)    NULL,
    SoLuongTon      FLOAT           NOT NULL DEFAULT 0,
    SoLuongBanDau   FLOAT           NOT NULL DEFAULT 0,
    DonGia          MONEY           NOT NULL DEFAULT 0, -- Giá nhập gần nhất
    MaNCC           NVARCHAR(10)    NULL,
    CONSTRAINT PK_HangHoa PRIMARY KEY (MaHH),
    CONSTRAINT FK_HangHoa_NCC FOREIGN KEY (MaNCC) REFERENCES NhaCungCap(MaNCC)
);
GO

-- 4. BẢNG LOẠI SẢN PHẨM
CREATE TABLE LoaiSanPham (
    MaLoai          NVARCHAR(10)    NOT NULL,
    TenLoai         NVARCHAR(100)   NOT NULL,
    CONSTRAINT PK_LoaiSP PRIMARY KEY (MaLoai)
);
GO

-- 5. BẢNG SẢN PHẨM
CREATE TABLE SanPham (
    MaSP            NVARCHAR(10)    NOT NULL,
    TenSP           NVARCHAR(150)   NOT NULL,
    MaLoai          NVARCHAR(10)    NULL,
    DonViTinh       NVARCHAR(20)    NULL,
    DonGia          MONEY           NOT NULL DEFAULT 0,
    TrangThai       NVARCHAR(50)    DEFAULT N'Đang bán',
    HinhAnh         NVARCHAR(255)   NULL,
    CONSTRAINT PK_SanPham PRIMARY KEY (MaSP),
    CONSTRAINT FK_SP_Loai FOREIGN KEY (MaLoai) REFERENCES LoaiSanPham(MaLoai)
);
GO

-- 6. BẢNG HÓA ĐƠN
CREATE TABLE HoaDon (
    SoHD            NVARCHAR(15)    NOT NULL,
    NgayLap         DATE            NOT NULL DEFAULT GETDATE(),
    GioLap          TIME            NOT NULL DEFAULT CAST(GETDATE() AS TIME),
    TenKhachHang    NVARCHAR(100)   DEFAULT N'Khách lẻ',
    MaNV            NVARCHAR(10)    NULL,
    TongTien        MONEY           NULL DEFAULT 0,
    TrangThai       NVARCHAR(50)    DEFAULT N'Chờ xác nhận',
    LoaiThanhToan   NVARCHAR(50)    NULL,
    GhiChu          NVARCHAR(255)   NULL,
    CONSTRAINT PK_HoaDon PRIMARY KEY (SoHD),
    CONSTRAINT FK_HoaDon_NV FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);
GO

-- 7. BẢNG CHI TIẾT HÓA ĐƠN
CREATE TABLE ChiTietHoaDon (
    SoHD            NVARCHAR(15)    NOT NULL,
    MaSP            NVARCHAR(10)    NOT NULL,
    SoLuong         INT             NOT NULL,
    DonGia          MONEY           NOT NULL,
    ThanhTien       AS (SoLuong * DonGia),
    CONSTRAINT PK_ChiTietHD PRIMARY KEY (SoHD, MaSP),
    CONSTRAINT FK_CTHD_HoaDon FOREIGN KEY (SoHD) REFERENCES HoaDon(SoHD),
    CONSTRAINT FK_CTHD_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP)
);
GO

-- 8. BẢNG CÔNG THỨC (Định mức tiêu hao nguyên liệu)
CREATE TABLE CongThuc (
    MaSP            NVARCHAR(10)    NOT NULL,
    MaHH            NVARCHAR(10)    NOT NULL,
    SoLuongCan      FLOAT           NOT NULL DEFAULT 1,
    CONSTRAINT PK_CongThuc PRIMARY KEY (MaSP, MaHH),
    CONSTRAINT FK_CT_SanPham FOREIGN KEY (MaSP) REFERENCES SanPham(MaSP),
    CONSTRAINT FK_CT_HangHoa FOREIGN KEY (MaHH) REFERENCES HangHoa(MaHH)
);
GO

-- 9. BẢNG LỊCH LÀM (Tối ưu hóa bảng lịch làm)
CREATE TABLE LichLam (
    MaNV            NVARCHAR(10)    NOT NULL,
    Thu2            NVARCHAR(20)    DEFAULT N'Nghỉ',
    Thu3            NVARCHAR(20)    DEFAULT N'Nghỉ',
    Thu4            NVARCHAR(20)    DEFAULT N'Nghỉ',
    Thu5            NVARCHAR(20)    DEFAULT N'Nghỉ',
    Thu6            NVARCHAR(20)    DEFAULT N'Nghỉ',
    Thu7            NVARCHAR(20)    DEFAULT N'Nghỉ',
    ChuNhat         NVARCHAR(20)    DEFAULT N'Nghỉ',
    CONSTRAINT PK_LichLam PRIMARY KEY (MaNV),
    CONSTRAINT FK_LichLam_NhanVien FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);
GO

-- 10. BẢNG PHIẾU NHẬP HÀNG
CREATE TABLE PhieuNhap (
    MaPN            NVARCHAR(15)    NOT NULL,
    NgayNhap        DATE            NOT NULL DEFAULT GETDATE(),
    MaNV            NVARCHAR(10)    NULL,
    TongTien        MONEY           DEFAULT 0,
    GhiChu          NVARCHAR(255)   NULL,
    CONSTRAINT PK_PhieuNhap PRIMARY KEY (MaPN),
    CONSTRAINT FK_PhieuNhap_NV FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);
GO

CREATE TABLE ChiTietPhieuNhap (
    MaPN            NVARCHAR(15)    NOT NULL,
    MaHH            NVARCHAR(10)    NOT NULL,
    SoLuong         FLOAT           NOT NULL,
    DonGiaNhap      MONEY           NOT NULL,
    ThanhTien       AS (SoLuong * DonGiaNhap),
    CONSTRAINT PK_ChiTietPN PRIMARY KEY (MaPN, MaHH),
    CONSTRAINT FK_CTPN_PhieuNhap FOREIGN KEY (MaPN) REFERENCES PhieuNhap(MaPN),
    CONSTRAINT FK_CTPN_HangHoa FOREIGN KEY (MaHH) REFERENCES HangHoa(MaHH)
);
GO

-- =============================================
-- DỮ LIỆU MẪU (KHỞI TẠO)
-- =============================================

-- Nhập dữ liệu mã nhân viên chính
INSERT INTO NhanVien (MaNV, HoTenNV, GioiTinh, NgaySinh, SDT, ChucVu, MatKhau) VALUES
(N'admin', N'Trân Thị Huyền', N'Nữ', '1992-03-10', N'0934567890', N'Quản lý', N'1234'),
(N'NV01', N'Phạm Thị Dung', N'Nữ', '1992-03-10', N'0934567890', N'Nhân viên bán hàng', N'123'),
(N'NV03', N'Nguyễn Quang Hải', N'Nam', '1995-05-12', N'0966778899', N'Pha chế', N'123');

-- Nhập loại sản phẩm
INSERT INTO LoaiSanPham (MaLoai, TenLoai) VALUES
(N'COFFEE', N'Cà phê'),
(N'TEA', N'Trà'),
(N'CAKE', N'Bánh'),
(N'SODA', N'Đồ uống có ga');

-- Nhập nhà cung cấp
INSERT INTO NhaCungCap (MaNCC, TenNCC, SDT, DiaChi) VALUES
(N'NCC01', N'Công ty Cà phê Arabica', N'0901112222', N'Lâm Đồng'),
(N'NCC02', N'Thế giới Sữa', N'0903334444', N'Bình Dương'),
(N'NCC03', N'Siêu thị Nguyên Liệu Q1', N'0905556666', N'TP. Hồ Chí Minh'),
(N'NCC04', N'Tiệm Bánh Ngọt HomeMade', N'0907778888', N'TP. Hồ Chí Minh');

-- Nhập nguyên liệu
INSERT INTO HangHoa (MaHH, TenHH, DonViTinh, SoLuongTon, SoLuongBanDau, DonGia, MaNCC) VALUES
(N'HH01', N'Cà phê hạt Arabica', N'Kg', 10, 10, 150000, N'NCC01'),
(N'HH02', N'Sữa tươi thanh trùng', N'Lít', 20, 20, 30000, N'NCC02'),
(N'HH03', N'Đường trắng', N'Kg', 15, 15, 18000, N'NCC01'),
(N'HH04', N'Sữa đặc Ngôi Sao Phươmg Nam', N'Lon', 50, 50, 22000, N'NCC02'),
(N'HH05', N'Đào miếng ngâm', N'Lon', 12, 12, 45000, N'NCC03'),
(N'HH06', N'Syrup Blue Curacao', N'Chai', 5, 5, 120000, N'NCC03'),
(N'HH07', N'Cốt bánh Tiramisu', N'Cái', 20, 20, 15000, N'NCC04'),
(N'HH08', N'Trà Nhài thượng hạng', N'Kg', 5, 5, 350000, N'NCC03');

-- Nhập sản phẩm
INSERT INTO SanPham (MaSP, TenSP, MaLoai, DonViTinh, DonGia) VALUES
(N'SP01', N'Cà phê Đen', N'COFFEE', N'Ly', 25000),
(N'SP02', N'Cà phê Sữa', N'COFFEE', N'Ly', 30000),
(N'SP03', N'Trà Sữa Matcha', N'TEA', N'Ly', 45000),
(N'SP04', N'Bạc Xỉu', N'COFFEE', N'Ly', 35000),
(N'SP05', N'Trà Đào Cam Sả', N'TEA', N'Ly', 40000),
(N'SP06', N'Soda Blue Ocean', N'SODA', N'Ly', 38000),
(N'SP07', N'Bánh Tiramisu', N'CAKE', N'Cái', 45000),
(N'SP08', N'Trà Nhài Macchiato', N'TEA', N'Ly', 42000);

-- Nhập công thức (Định mức tiêu hao)
INSERT INTO CongThuc (MaSP, MaHH, SoLuongCan) VALUES
(N'SP01', N'HH01', 0.02), -- 20g cà phê
(N'SP01', N'HH03', 0.01), -- 10g đường
(N'SP02', N'HH01', 0.02),
(N'SP02', N'HH04', 0.05), -- 50ml sữa đặc
(N'SP02', N'HH03', 0.005),
(N'SP04', N'HH01', 0.015), -- Bạc xỉu: ít cafe
(N'SP04', N'HH02', 0.1),    -- 100ml sữa tươi
(N'SP04', N'HH04', 0.04),   -- 40ml sữa đặc
(N'SP05', N'HH08', 0.01),   -- 10g trà nhài (thế trà đào)
(N'SP05', N'HH05', 0.25),   -- 1/4 lon đào
(N'SP05', N'HH03', 0.02),
(N'SP06', N'HH06', 0.03),   -- 30ml syrup
(N'SP06', N'HH03', 0.01),
(N'SP07', N'HH07', 1.0),    -- 1 cốt bánh
(N'SP08', N'HH08', 0.015),
(N'SP08', N'HH02', 0.05),   -- Macchiato layer
(N'SP08', N'HH03', 0.01);

-- Nhập hóa đơn mẫu (Format mới HDxx)
INSERT INTO HoaDon (SoHD, MaNV, TongTien, TrangThai, LoaiThanhToan) VALUES
(N'HD01', N'NV01', 55000, N'Đã thanh toán', N'Tiền mặt'),
(N'HD02', N'NV01', 30000, N'Đã thanh toán', N'Chuyển khoản');

INSERT INTO ChiTietHoaDon (SoHD, MaSP, SoLuong, DonGia) VALUES
(N'HD01', N'SP01', 1, 25000),
(N'HD01', N'SP02', 1, 30000),
(N'HD02', N'SP02', 1, 30000);

GO
