# GreenField – Website quản lý sân bóng đá mini

Đồ án học phần **Chuyên đề ASP.NET** – Trường Đại học Trà Vinh

- Sinh viên thực hiện: **Bùi Thị Duy Huyên** – MSSV 470124178 – Lớp VX24TTK8
- Giảng viên hướng dẫn: **TS. Nguyễn Nhứt Lam**

## Giới thiệu
Website giúp khách hàng xem sân, tra cứu khung giờ trống và đặt sân trực tuyến; giúp chủ sân duyệt đơn, xác nhận thanh toán, quản lý sân, người dùng và thống kê doanh thu. Hệ thống chống đặt trùng lịch bằng thủ tục `sp_DatSan` (transaction, khóa UPDLOCK HOLDLOCK) kết hợp chỉ mục UNIQUE có lọc.

## Công nghệ
- ASP.NET Web Forms, C#, .NET Framework 4.8
- ADO.NET (SqlConnection, SqlCommand có tham số, SqlDataAdapter, DataSet)
- SQL Server 2025 Express, SQL Server Management Studio 22
- Visual Studio Community 2026

## Cấu trúc thư mục
| Thư mục | Nội dung |
|---|---|
| `setup/` | `QLSanBong.sql` – script tạo cơ sở dữ liệu, thủ tục và dữ liệu mẫu |
| `src/QLSanBong/` | Mã nguồn dự án Visual Studio |
| `progress-report/` | Báo cáo tiến độ thực hiện |
| `thesis/doc/` | Báo cáo đồ án (Word) |
| `thesis/pdf/` | Báo cáo đồ án (PDF) |
| `thesis/html/` | Báo cáo đồ án (HTML) |
| `thesis/abs/` | Tóm tắt đồ án |
| `thesis/refs/` | Tài liệu tham khảo |

## Hướng dẫn cài đặt và chạy
1. Cài **SQL Server Express** và **SQL Server Management Studio (SSMS)**.
2. Mở SSMS, kết nối tới `.\SQLEXPRESS` (Windows Authentication, chọn *Trust server certificate*), mở tệp `setup/QLSanBong.sql` và bấm **Execute (F5)**. Script tạo CSDL `QLSanBong` gồm 7 bảng, 5 thủ tục lưu trữ và dữ liệu mẫu.
3. Cài **Visual Studio** với workload *ASP.NET and web development* và *.NET Framework 4.8 targeting pack*.
4. Mở tệp `src/QLSanBong/QLSanBong.slnx`. Nếu tên máy chủ SQL khác `.\SQLEXPRESS`, sửa chuỗi kết nối `QLSanBong` trong `Web.config`.
5. Bấm **F5** để chạy. Visual Studio tự tải gói NuGet còn thiếu (thư mục `packages`) khi build lần đầu.

## Tài khoản dùng thử
| Vai trò | Tên đăng nhập | Mật khẩu |
|---|---|---|
| Quản trị viên | `admin` | `123456` |
| Khách hàng | `nguyenvanan` | `123456` |

## Chức năng chính
**Khách hàng:** đăng ký, đăng nhập (ghi nhớ bằng Cookie), xem và tìm kiếm sân, xem bảng giá, tra cứu khung giờ trống theo ngày, đặt sân, xem lịch sử và hủy đơn.

**Quản trị viên:** trang tổng quan, duyệt / hủy đơn, xác nhận thanh toán, quản lý sân (thêm, sửa, xóa, tải ảnh), khóa / mở khóa người dùng, thống kê doanh thu theo sân và theo tháng, xuất XML.
