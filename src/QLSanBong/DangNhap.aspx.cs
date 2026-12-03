using System;
using System.Data;
using System.Data.SqlClient;
using System.Web;
using System.Web.UI;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class DangNhap : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Đọc Cookie: nếu lần trước có "Ghi nhớ" thì điền sẵn tên đăng nhập
                HttpCookie ck = Request.Cookies["TenDangNhap"];
                if (ck != null)
                {
                    txtTenDangNhap.Text = ck.Value;
                    chkGhiNho.Checked = true;
                }
            }
        }

        protected void btnDangNhap_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;

            // Câu SQL có tham số, mật khẩu được băm SHA-256 trước khi so sánh
            string sql = "SELECT MaND, HoTen, VaiTro, TrangThai FROM NguoiDung " +
                         "WHERE TenDangNhap = @TenDangNhap AND MatKhau = @MatKhau";
            DataTable dt = DataProvider.LayBang(sql,
                new SqlParameter("@TenDangNhap", txtTenDangNhap.Text.Trim()),
                new SqlParameter("@MatKhau", TienIch.BamMatKhau(txtMatKhau.Text)));

            if (dt.Rows.Count == 0)
            {
                lblThongBao.Text = "Sai tên đăng nhập hoặc mật khẩu.";
                return;
            }

            DataRow r = dt.Rows[0];
            if (!Convert.ToBoolean(r["TrangThai"]))
            {
                lblThongBao.Text = "Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.";
                return;
            }

            // Lưu thông tin đăng nhập vào Session
            Session["MaND"] = r["MaND"];
            Session["TenDangNhap"] = txtTenDangNhap.Text.Trim();
            Session["HoTen"] = r["HoTen"].ToString();
            Session["VaiTro"] = r["VaiTro"].ToString();

            // Ghi nhớ tên đăng nhập bằng Cookie trong 7 ngày
            HttpCookie cookie = new HttpCookie("TenDangNhap", txtTenDangNhap.Text.Trim());
            cookie.HttpOnly = true;
            cookie.Expires = chkGhiNho.Checked ? DateTime.Now.AddDays(7) : DateTime.Now.AddDays(-1);
            Response.Cookies.Add(cookie);

            // Quay lại trang trước đó (QueryString ReturnUrl) hoặc về trang chủ
            string returnUrl = Request.QueryString["ReturnUrl"];
            if (!string.IsNullOrEmpty(returnUrl) && returnUrl.StartsWith("/") && !returnUrl.StartsWith("//"))
                Response.Redirect(returnUrl);
            else
                Response.Redirect("~/Default.aspx");
        }
    }
}