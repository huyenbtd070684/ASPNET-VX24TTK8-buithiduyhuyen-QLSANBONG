using System;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QLSanBong.Admin
{
    public partial class Admin : MasterPage
    {
        // Kiểm tra quyền ngay từ đầu, trước khi trang con chạy
        protected void Page_Init(object sender, EventArgs e)
        {
            if (Session["MaND"] == null)
            {
                // Chưa đăng nhập: chuyển sang Đăng nhập, xong quay lại trang quản trị
                Response.Redirect("~/DangNhap.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl));
            }
            else if (Session["VaiTro"] == null || Session["VaiTro"].ToString() != "Admin")
            {
                // Đã đăng nhập nhưng không phải Admin: về trang chủ
                Response.Redirect("~/Default.aspx");
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            litHoTen.Text = Server.HtmlEncode(Session["HoTen"].ToString());

            // Tô sáng mục menu của trang đang mở
            string trangHienTai = Request.AppRelativeCurrentExecutionFilePath;
            foreach (HyperLink lnk in new[] { lnkTongQuan, lnkDonDatSan, lnkQuanLySan, lnkNguoiDung, lnkThongKe })
            {
                if (string.Equals(lnk.NavigateUrl, trangHienTai, StringComparison.OrdinalIgnoreCase))
                    lnk.CssClass = "dang-chon";
            }
        }

        protected void lnkDangXuat_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Default.aspx");
        }
    }
}