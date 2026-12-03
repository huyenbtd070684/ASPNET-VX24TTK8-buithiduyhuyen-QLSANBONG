# Tóm tắt đồ án

**Đề tài:** Xây dựng website quản lý sân bóng đá mini (GreenField) – Bùi Thị Duy Huyên, MSSV 470124178, lớp VX24TTK8


**Vấn đề nghiên cứu.** Các cơ sở cho thuê sân bóng đá mini hiện chủ yếu nhận đặt sân qua điện thoại và ghi chép thủ công nên thường trùng lịch, khách hàng khó biết sân còn trống, chủ sân khó tổng hợp doanh thu. Đề tài xây dựng một website giúp khách hàng tự tra cứu, đặt sân trực tuyến và giúp chủ sân quản lý toàn bộ hoạt động kinh doanh.

**Hướng tiếp cận.** Đề tài tìm hiểu ASP.NET và so sánh ba mô hình Web Forms, MVC, Razor Pages; khảo sát nghiệp vụ; phân tích, thiết kế bằng sơ đồ use case, mô hình dữ liệu quan hệ và lưu đồ; cài đặt bằng ASP.NET Web Forms trên .NET Framework 4.8, C#, ADO.NET, SQL Server 2025 Express theo kiến trúc ba tầng; chạy thử trên IIS Express và quản lý mã nguồn bằng GitHub.

**Cách giải quyết.** Cơ sở dữ liệu 7 bảng đạt dạng chuẩn 3 với hệ thống ràng buộc toàn vẹn chặt chẽ. Vấn đề đặt trùng lịch được giải quyết bằng thủ tục lưu trữ có giao tác và khóa cập nhật, kết hợp chỉ mục duy nhất có lọc trên tổ hợp sân – ngày – khung giờ; giá thuê tính tự động theo loại sân, khung giờ, loại ngày.

**Kết quả.** Website GreenField hoàn thành 12/16 yêu cầu chức năng thuộc hai phân hệ khách hàng và quản trị: đăng ký, đăng nhập, tìm kiếm tương đối, tra cứu khung giờ trống, đặt sân, hủy đơn, quản lý sân, đơn đặt sân, người dùng, thống kê doanh thu và xuất XML. Các kịch bản kiểm thử đều đạt, không phát sinh trùng lịch kể cả khi nhiều người đặt đồng thời.

