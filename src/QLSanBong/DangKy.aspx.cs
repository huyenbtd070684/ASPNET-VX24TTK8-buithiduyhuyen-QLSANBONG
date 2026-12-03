using System;
using System.Data.SqlClient;
using System.Web.UI;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class DangKy : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnDangKy_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;

            string tenDangNhap = txtTenDangNhap.Text.Trim();

            // 1. Kiểm tra tên đăng nhập đã tồn tại chưa
            object dem = DataProvider.LayGiaTri(
                "SELECT COUNT(*) FROM NguoiDung WHERE TenDangNhap = @TenDangNhap",
                new SqlParameter("@TenDangNhap", tenDangNhap));
            if (Convert.ToInt32(dem) > 0)
            {
                lblThongBao.CssClass = "loi";
                lblThongBao.Text = "Tên đăng nhập đã có người sử dụng, vui lòng chọn tên khác.";
                return;
            }

            // 2. Thêm người dùng mới (vai trò Khách hàng, mật khẩu băm SHA-256)
            string sql = "INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, SoDienThoai, Email, VaiTro, TrangThai, NgayTao) " +
                         "VALUES (@TenDangNhap, @MatKhau, @HoTen, @SoDienThoai, @Email, N'KhachHang', 1, GETDATE())";
            try
            {
                DataProvider.ThucThi(sql,
                    new SqlParameter("@TenDangNhap", tenDangNhap),
                    new SqlParameter("@MatKhau", TienIch.BamMatKhau(txtMatKhau.Text)),
                    new SqlParameter("@HoTen", txtHoTen.Text.Trim()),
                    new SqlParameter("@SoDienThoai", txtSoDienThoai.Text.Trim()),
                    new SqlParameter("@Email", string.IsNullOrWhiteSpace(txtEmail.Text)
                                               ? (object)DBNull.Value : txtEmail.Text.Trim()));

                lblThongBao.CssClass = "thong-bao";
                lblThongBao.Text = "Đăng ký thành công! Bạn có thể đăng nhập ngay.";
                txtTenDangNhap.Text = txtHoTen.Text = txtSoDienThoai.Text = txtEmail.Text = "";
            }
            catch (SqlException ex)
            {
                lblThongBao.CssClass = "loi";
                lblThongBao.Text = "Không thể đăng ký: " + ex.Message;
            }
        }
    }
}